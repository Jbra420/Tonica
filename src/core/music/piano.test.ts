import { isBlackKey, listPianoKeys } from './piano';

describe('isBlackKey', () => {
  it('knows the black keys of an octave', () => {
    const blacks = Array.from({ length: 12 }, (_, offset) => 60 + offset).filter(isBlackKey);
    expect(blacks).toEqual([61, 63, 66, 68, 70]);
  });
});

describe('listPianoKeys', () => {
  it('lists one octave with white indexes', () => {
    const keys = listPianoKeys(60, 71);
    expect(keys).toHaveLength(12);
    expect(keys.filter((key) => !key.isBlack).map((key) => key.whiteIndex)).toEqual([
      0, 1, 2, 3, 4, 5, 6,
    ]);
    expect(keys.find((key) => key.midi === 61)).toEqual({ midi: 61, isBlack: true, whiteIndex: 0 });
  });

  it('widens a range that starts or ends on a black key', () => {
    const keys = listPianoKeys(61, 66);
    expect(keys[0].midi).toBe(60);
    expect(keys[keys.length - 1].midi).toBe(67);
  });
});
