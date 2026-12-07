import {
  describeStringTuning,
  findClosestString,
  findFretPositions,
  STANDARD_TUNING,
} from './guitar-tuning';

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

describe('describeStringTuning', () => {
  it('is in tune within ±5 cents of the closest string', () => {
    expect(describeStringTuning(40, 4)).toMatchObject({ status: 'in-tune' });
    expect(describeStringTuning(40, 4).guitarString.stringNumber).toBe(6);
  });

  it('says flat or sharp with the offset from the string, not from the nearest note', () => {
    // A2 string played at G#2 + 30 cents is 70 cents flat.
    const flat = describeStringTuning(44, 30);
    expect(flat.guitarString.stringNumber).toBe(5);
    expect(flat.offsetCents).toBeCloseTo(-70, 6);
    expect(flat.status).toBe('flat');
    expect(describeStringTuning(64, 12).status).toBe('sharp');
  });
});

describe('findFretPositions', () => {
  it('lists every playable position within the frets', () => {
    expect(findFretPositions(45, 5)).toEqual([
      { stringNumber: 5, fret: 0 },
      { stringNumber: 6, fret: 5 },
    ]);
    expect(findFretPositions(30, 5)).toEqual([]);
  });
});
