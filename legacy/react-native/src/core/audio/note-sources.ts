import type { NoteEvent } from '../schemas';

const NOTE_ON_STATUS = 0x90;
const STATUS_TYPE_MASK = 0xf0;

/**
 * Reads a raw MIDI message. Returns the note of a Note On with velocity > 0;
 * Note Off, Note On with velocity 0 and any other message give null.
 */
export function parseMidiNoteOn(
  data: ArrayLike<number>,
): { midi: number; velocity: number } | null {
  if (data.length < 3) return null;
  const isNoteOn = (data[0] & STATUS_TYPE_MASK) === NOTE_ON_STATUS;
  if (!isNoteOn || data[2] === 0) return null;
  return { midi: data[1] & 0x7f, velocity: data[2] & 0x7f };
}

/** NoteEvent for a key of a MIDI keyboard. */
export function createMidiNoteEvent(
  midi: number,
  velocity: number,
  timestampMs: number,
): NoteEvent {
  return { midi, offsetCents: 0, confidence: 1, velocity, source: 'midi', timestampMs };
}

/** NoteEvent for a key pressed on the on-screen keyboard. */
export function createTouchNoteEvent(midi: number, timestampMs: number): NoteEvent {
  return { midi, offsetCents: 0, confidence: 1, source: 'touch', timestampMs };
}
