import { Midi } from 'tonal';

export type GuitarString = {
  /** 1 = high E, 6 = low E (the usual guitarist numbering). */
  stringNumber: number;
  midi: number;
};

const STANDARD_TUNING_NOTES = ['E4', 'B3', 'G3', 'D3', 'A2', 'E2'] as const;

/** Standard tuning E2 A2 D3 G3 B3 E4, listed from string 1 to string 6. */
export const STANDARD_TUNING: readonly GuitarString[] = STANDARD_TUNING_NOTES.map(
  (note, index) => ({ stringNumber: index + 1, midi: Midi.toMidi(note) as number }),
);

/** The open string closest to a (fractional) midi value. */
export function findClosestString(
  fractionalMidi: number,
  tuning: readonly GuitarString[] = STANDARD_TUNING,
): GuitarString {
  return tuning.reduce((closest, current) =>
    Math.abs(current.midi - fractionalMidi) < Math.abs(closest.midi - fractionalMidi)
      ? current
      : closest,
  );
}
