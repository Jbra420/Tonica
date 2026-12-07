import { Interval } from 'tonal';

export type PitchDirection = 'up' | 'down' | 'same';

/** Semitones from `fromMidi` to `toMidi` (positive = up). */
export function measureSemitones(fromMidi: number, toMidi: number): number {
  return toMidi - fromMidi;
}

export function findPitchDirection(fromMidi: number, toMidi: number): PitchDirection {
  if (toMidi > fromMidi) return 'up';
  if (toMidi < fromMidi) return 'down';
  return 'same';
}

/** Interval name from tonal, e.g. `3M` for 4 semitones, `-5P` for 7 down. */
export function nameInterval(fromMidi: number, toMidi: number): string {
  return Interval.fromSemitones(measureSemitones(fromMidi, toMidi));
}
