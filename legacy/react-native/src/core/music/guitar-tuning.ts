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

/** A string is in tune within ±5 cents (CLAUDE.md goal for the tuner). */
export const IN_TUNE_TOLERANCE_CENTS = 5;

export type TuningStatus = 'in-tune' | 'flat' | 'sharp';

export type StringTuning = {
  guitarString: GuitarString;
  /** Deviation from the open string's pitch (negative = too low). */
  offsetCents: number;
  status: TuningStatus;
};

/** Which string the player is tuning and how far it is from its target. */
export function describeStringTuning(
  midi: number,
  offsetCents: number,
  tuning: readonly GuitarString[] = STANDARD_TUNING,
): StringTuning {
  const fractionalMidi = midi + offsetCents / 100;
  const guitarString = findClosestString(fractionalMidi, tuning);
  const stringOffsetCents = (fractionalMidi - guitarString.midi) * 100;
  let status: TuningStatus = 'in-tune';
  if (stringOffsetCents < -IN_TUNE_TOLERANCE_CENTS) status = 'flat';
  if (stringOffsetCents > IN_TUNE_TOLERANCE_CENTS) status = 'sharp';
  return { guitarString, offsetCents: stringOffsetCents, status };
}

/** Every (string, fret) where a midi note can be played, up to `fretCount`. */
export function findFretPositions(
  midi: number,
  fretCount: number,
  tuning: readonly GuitarString[] = STANDARD_TUNING,
): { stringNumber: number; fret: number }[] {
  return tuning
    .map((guitarString) => ({
      stringNumber: guitarString.stringNumber,
      fret: midi - guitarString.midi,
    }))
    .filter((position) => position.fret >= 0 && position.fret <= fretCount);
}
