import {
  requestMIDIAccess,
  type MIDIAccess,
  type MIDIInput,
  type MIDIMessageEvent,
} from 'react-native-midi-api';

import { createMidiNoteEvent, parseMidiNoteOn, publishNoteEvent } from '@/core/audio';

export type MidiStatus =
  | { kind: 'off' }
  | { kind: 'unavailable' }
  | { kind: 'waiting' }
  | { kind: 'connected'; deviceNames: string[] };

type StatusListener = (status: MidiStatus) => void;

let access: MIDIAccess | null = null;
let status: MidiStatus = { kind: 'off' };
const statusListeners = new Set<StatusListener>();
const attachedInputIds = new Set<string>();

function setStatus(next: MidiStatus): void {
  status = next;
  statusListeners.forEach((listener) => listener(next));
}

function handleMessage(event: MIDIMessageEvent): void {
  if (!event.data) return;
  const note = parseMidiNoteOn(event.data);
  if (!note) return;
  // timeStamp (W3C) is in the performance.now() domain; receivedTime is its older alias.
  const { timeStamp } = event as MIDIMessageEvent & { timeStamp?: number };
  const timestampMs = timeStamp ?? event.receivedTime ?? performance.now();
  publishNoteEvent(createMidiNoteEvent(note.midi, note.velocity, timestampMs));
}

/**
 * Listens to every connected input. Called again on every hot-plug event, so a
 * keyboard that is unplugged and plugged back in is picked up automatically.
 */
function attachInputs(): void {
  if (!access) return;
  const connected: MIDIInput[] = [];
  access.inputs.forEach((input) => {
    if (input.state !== 'connected') {
      attachedInputIds.delete(input.id);
      return;
    }
    connected.push(input);
    if (!attachedInputIds.has(input.id)) {
      input.onmidimessage = handleMessage;
      attachedInputIds.add(input.id);
    }
  });
  setStatus(
    connected.length > 0
      ? { kind: 'connected', deviceNames: connected.map((input) => input.name || input.id) }
      : { kind: 'waiting' },
  );
}

/** Starts listening to MIDI keyboards (RF-04). Safe to call more than once. */
export async function startMidiInput(): Promise<MidiStatus> {
  if (access) return status;
  try {
    access = await requestMIDIAccess({ sysex: false });
  } catch {
    setStatus({ kind: 'unavailable' });
    return status;
  }
  access.onstatechange = () => attachInputs();
  attachInputs();
  return status;
}

export function stopMidiInput(): void {
  if (!access) return;
  access.inputs.forEach((input) => {
    input.onmidimessage = null;
  });
  access.onstatechange = null;
  access = null;
  attachedInputIds.clear();
  setStatus({ kind: 'off' });
}

export function getMidiStatus(): MidiStatus {
  return status;
}

export function subscribeToMidiStatus(listener: StatusListener): () => void {
  statusListeners.add(listener);
  return () => {
    statusListeners.delete(listener);
  };
}
