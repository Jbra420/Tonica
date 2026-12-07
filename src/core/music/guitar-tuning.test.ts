import { findClosestString, STANDARD_TUNING } from './guitar-tuning';

describe('STANDARD_TUNING', () => {
  it('is E4 B3 G3 D3 A2 E2 from string 1 to 6', () => {
    expect(STANDARD_TUNING.map((guitarString) => guitarString.midi)).toEqual([
      64, 59, 55, 50, 45, 40,
    ]);
    expect(STANDARD_TUNING.map((guitarString) => guitarString.stringNumber)).toEqual([
      1, 2, 3, 4, 5, 6,
    ]);
  });
});

describe('findClosestString', () => {
  it('finds the string for an in-tune or slightly detuned note', () => {
    expect(findClosestString(40).stringNumber).toBe(6);
    expect(findClosestString(44.7).stringNumber).toBe(5);
    expect(findClosestString(55.2).stringNumber).toBe(3);
    expect(findClosestString(63.6).stringNumber).toBe(1);
  });
});
