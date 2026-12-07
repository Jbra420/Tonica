import { subscribeToNoteEvents } from '@/core/audio';
import type { NoteEvent } from '@/core/schemas';

import { getMidiStatus, startMidiInput, stopMidiInput } from './midi-input';

type FakeInput = {
  id: string;
  name: string;
  state: 'connected' | 'disconnected';
  onmidimessage:
    ((event: { data: Uint8Array; timeStamp: number; receivedTime: number }) => void) | null;
};

const fakeAccess = {
  inputs: new Map<string, FakeInput>(),
  onstatechange: null as null | (() => void),
};
const mockRequestMIDIAccess = jest.fn(async () => fakeAccess);

jest.mock('react-native-midi-api', () => ({
  requestMIDIAccess: () => mockRequestMIDIAccess(),
}));

function plug(id: string): FakeInput {
  const input: FakeInput = { id, name: `Keyboard ${id}`, state: 'connected', onmidimessage: null };
  fakeAccess.inputs.set(id, input);
  fakeAccess.onstatechange?.();
  return input;
}

function press(input: FakeInput, midi: number, velocity = 80): void {
  input.onmidimessage?.({
    data: new Uint8Array([0x90, midi, velocity]),
    timeStamp: 42,
    receivedTime: 42,
  });
}

afterEach(() => {
  stopMidiInput();
  fakeAccess.inputs.clear();
  jest.clearAllMocks();
});

describe('midi input adapter', () => {
  it('publishes Note On as midi NoteEvents and ignores Note Off', async () => {
    const received: NoteEvent[] = [];
    const unsubscribe = subscribeToNoteEvents((event) => received.push(event));
    const input = plug('a');
    await startMidiInput();

    press(input, 60, 100);
    input.onmidimessage?.({ data: new Uint8Array([0x80, 60, 0]), timeStamp: 50, receivedTime: 50 });
    unsubscribe();

    expect(received).toEqual([
      { midi: 60, offsetCents: 0, confidence: 1, velocity: 100, source: 'midi', timestampMs: 42 },
    ]);
    expect(getMidiStatus()).toEqual({ kind: 'connected', deviceNames: ['Keyboard a'] });
  });

  it('reconnects when the keyboard is unplugged and plugged back in', async () => {
    await startMidiInput();
    expect(getMidiStatus()).toEqual({ kind: 'waiting' });

    const first = plug('a');
    expect(getMidiStatus().kind).toBe('connected');

    first.state = 'disconnected';
    fakeAccess.onstatechange?.();
    expect(getMidiStatus()).toEqual({ kind: 'waiting' });

    // The platform may hand back a new port object for the same device.
    const again = plug('a');
    const received: number[] = [];
    const unsubscribe = subscribeToNoteEvents((event) => received.push(event.midi));
    press(again, 64);
    unsubscribe();
    expect(received).toEqual([64]);
  });

  it('reports unavailable when MIDI access is refused', async () => {
    mockRequestMIDIAccess.mockRejectedValueOnce(new Error('no midi'));
    expect(await startMidiInput()).toEqual({ kind: 'unavailable' });
  });
});
