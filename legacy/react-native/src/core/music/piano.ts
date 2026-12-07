import { Midi } from 'tonal';

const BLACK_KEY_CHROMAS = new Set([1, 3, 6, 8, 10]);

export type PianoKey = {
  midi: number;
  isBlack: boolean;
  /** For white keys, its position among white keys; for black keys, the white key on its left. */
  whiteIndex: number;
};

export function isBlackKey(midi: number): boolean {
  return BLACK_KEY_CHROMAS.has(Midi.chroma(midi));
}

/**
 * Keys from `lowMidi` to `highMidi`. The range is widened to start and end on a
 * white key so the keyboard never begins or ends with half a black key.
 */
export function listPianoKeys(lowMidi: number, highMidi: number): PianoKey[] {
  const start = isBlackKey(lowMidi) ? lowMidi - 1 : lowMidi;
  const end = isBlackKey(highMidi) ? highMidi + 1 : highMidi;
  const keys: PianoKey[] = [];
  let whiteIndex = -1;
  for (let midi = start; midi <= end; midi += 1) {
    const isBlack = isBlackKey(midi);
    if (!isBlack) whiteIndex += 1;
    keys.push({ midi, isBlack, whiteIndex });
  }
  return keys;
}
