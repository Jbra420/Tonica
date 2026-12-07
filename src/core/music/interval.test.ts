import { findPitchDirection, measureSemitones, nameInterval } from './interval';

describe('intervals', () => {
  it('measures signed semitones', () => {
    expect(measureSemitones(60, 67)).toBe(7);
    expect(measureSemitones(67, 60)).toBe(-7);
  });

  it('finds the direction', () => {
    expect(findPitchDirection(60, 64)).toBe('up');
    expect(findPitchDirection(64, 60)).toBe('down');
    expect(findPitchDirection(60, 60)).toBe('same');
  });

  it('names intervals with tonal', () => {
    expect(nameInterval(60, 64)).toBe('3M');
    expect(nameInterval(60, 67)).toBe('5P');
    expect(nameInterval(67, 60)).toBe('-5P');
  });
});
