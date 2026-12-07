import { Midi } from 'tonal';

export const A4_FREQUENCY_HZ = 440;
export const CENTS_PER_SEMITONE = 100;

const SOLFEGE_BY_LETTER: Record<string, string> = {
  C: 'Do',
  D: 'Re',
  E: 'Mi',
  F: 'Fa',
  G: 'Sol',
  A: 'La',
  B: 'Si',
};

export type NoteNotation = 'letter' | 'solfege';

export function convertMidiToFrequencyHz(midi: number): number {
  return Midi.midiToFreq(midi, A4_FREQUENCY_HZ);
}

/**
 * Exact (fractional) midi number of a frequency. tonal's `freqToMidi` rounds to
 * two decimals (1 cent), so the log is computed here to keep sub-cent precision.
 */
export function convertFrequencyHzToFractionalMidi(frequencyHz: number): number {
  return 69 + 12 * Math.log2(frequencyHz / A4_FREQUENCY_HZ);
}

/** Nearest midi note and the deviation from it in cents (-50..50). */
export function findNearestNote(frequencyHz: number): { midi: number; offsetCents: number } {
  const fractionalMidi = convertFrequencyHzToFractionalMidi(frequencyHz);
  const midi = Math.round(fractionalMidi);
  return { midi, offsetCents: (fractionalMidi - midi) * CENTS_PER_SEMITONE };
}

/** Cents from `referenceHz` to `frequencyHz` (positive = sharp). */
export function measureCents(frequencyHz: number, referenceHz: number): number {
  return 1200 * Math.log2(frequencyHz / referenceHz);
}

/**
 * Display name of a midi note, e.g. `C#4` or `Do#4`. Only for showing notes:
 * notes are stored and compared as midi numbers.
 */
export function formatNoteName(
  midi: number,
  options: { notation?: NoteNotation; hasOctave?: boolean } = {},
): string {
  const { notation = 'solfege', hasOctave = true } = options;
  const name = Midi.midiToNoteName(midi, { sharps: true, pitchClass: !hasOctave });
  if (notation === 'letter') return name;
  const letter = name.charAt(0);
  return `${SOLFEGE_BY_LETTER[letter]}${name.slice(1)}`;
}

/** Same pitch class (C, C#...) regardless of octave. */
export function isSamePitchClass(midiA: number, midiB: number): boolean {
  return Midi.chroma(midiA) === Midi.chroma(midiB);
}
