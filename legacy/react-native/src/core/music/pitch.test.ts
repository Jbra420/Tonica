import {
  convertFrequencyHzToFractionalMidi,
  convertMidiToFrequencyHz,
  findNearestNote,
  formatNoteName,
  isSamePitchClass,
  measureCents,
} from './pitch';

describe('convertMidiToFrequencyHz', () => {
  it.each([
    [69, 440],
    [60, 261.6256],
    [40, 82.4069],
    [21, 27.5],
  ])('midi %d -> %f Hz', (midi, frequencyHz) => {
    expect(convertMidiToFrequencyHz(midi)).toBeCloseTo(frequencyHz, 3);
  });
});

describe('convertFrequencyHzToFractionalMidi', () => {
  it('inverts convertMidiToFrequencyHz', () => {
    for (let midi = 21; midi <= 108; midi += 1) {
      expect(convertFrequencyHzToFractionalMidi(convertMidiToFrequencyHz(midi))).toBeCloseTo(
        midi,
        9,
      );
    }
  });
});

describe('findNearestNote', () => {
  it('returns the exact note with 0 cents', () => {
    const result = findNearestNote(440);
    expect(result.midi).toBe(69);
    expect(result.offsetCents).toBeCloseTo(0, 9);
  });

  it('measures sharp and flat deviations with sub-cent precision', () => {
    const sharp = findNearestNote(440 * 2 ** (12.3 / 1200));
    expect(sharp.midi).toBe(69);
    expect(sharp.offsetCents).toBeCloseTo(12.3, 6);

    const flat = findNearestNote(82.4069 * 2 ** (-30 / 1200));
    expect(flat.midi).toBe(40);
    expect(flat.offsetCents).toBeCloseTo(-30, 2);
  });

  it('rounds to the next note past 50 cents', () => {
    expect(findNearestNote(440 * 2 ** (60 / 1200)).midi).toBe(70);
  });
});

describe('measureCents', () => {
  it('is 1200 for an octave and negative when flat', () => {
    expect(measureCents(880, 440)).toBeCloseTo(1200, 9);
    expect(measureCents(430, 440)).toBeLessThan(0);
  });
});

describe('formatNoteName', () => {
  it('uses solfege with sharps by default', () => {
    expect(formatNoteName(60)).toBe('Do4');
    expect(formatNoteName(61)).toBe('Do#4');
    expect(formatNoteName(67)).toBe('Sol4');
  });

  it('supports letter names and dropping the octave', () => {
    expect(formatNoteName(69, { notation: 'letter' })).toBe('A4');
    expect(formatNoteName(70, { notation: 'letter', hasOctave: false })).toBe('A#');
    expect(formatNoteName(71, { hasOctave: false })).toBe('Si');
  });
});

describe('isSamePitchClass', () => {
  it('ignores the octave', () => {
    expect(isSamePitchClass(60, 72)).toBe(true);
    expect(isSamePitchClass(60, 61)).toBe(false);
  });
});
