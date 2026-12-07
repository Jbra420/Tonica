import { generateQuestions } from './generate-questions';
import { createRandomSource, pickInteger } from './random';
import { CHOOSE_ANSWER_EXERCISE, PLAY_NOTE_EXERCISE } from './test-fixtures';

describe('createRandomSource', () => {
  it('is deterministic for a seed and stays in [0, 1)', () => {
    const first = createRandomSource(42);
    const second = createRandomSource(42);
    for (let index = 0; index < 1000; index += 1) {
      const value = first();
      expect(value).toBe(second());
      expect(value).toBeGreaterThanOrEqual(0);
      expect(value).toBeLessThan(1);
    }
  });

  it('pickInteger covers both ends of the range', () => {
    const random = createRandomSource(7);
    const values = new Set(Array.from({ length: 500 }, () => pickInteger(random, 1, 3)));
    expect([...values].sort()).toEqual([1, 2, 3]);
  });
});

describe('generateQuestions', () => {
  it('gives the same questions for the same seed', () => {
    const options = { instrument: 'guitar' as const, seed: 123 };
    expect(generateQuestions(PLAY_NOTE_EXERCISE, options)).toEqual(
      generateQuestions(PLAY_NOTE_EXERCISE, options),
    );
    expect(generateQuestions(PLAY_NOTE_EXERCISE, options)).not.toEqual(
      generateQuestions(PLAY_NOTE_EXERCISE, { ...options, seed: 124 }),
    );
  });

  it('play-note uses the range of the instrument and never repeats a note twice in a row', () => {
    for (const instrument of ['guitar', 'piano'] as const) {
      const range = PLAY_NOTE_EXERCISE.noteRanges[instrument]!;
      const questions = generateQuestions(PLAY_NOTE_EXERCISE, { instrument, seed: 9 });
      expect(questions).toHaveLength(10);
      questions.forEach((question, index) => {
        if (question.kind !== 'play-note') throw new Error('wrong kind');
        expect(question.targetMidi).toBeGreaterThanOrEqual(range.lowMidi);
        expect(question.targetMidi).toBeLessThanOrEqual(range.highMidi);
        const previous = questions[index - 1];
        if (previous?.kind === 'play-note')
          expect(question.targetMidi).not.toBe(previous.targetMidi);
      });
    }
  });

  it('play-note fails clearly when the instrument has no range', () => {
    const guitarOnly = {
      ...PLAY_NOTE_EXERCISE,
      noteRanges: { guitar: { lowMidi: 40, highMidi: 41 } },
    };
    expect(() => generateQuestions(guitarOnly, { instrument: 'piano', seed: 1 })).toThrow(
      /no note range/,
    );
  });

  it('pitch-direction questions stay in range and have the right answer', () => {
    const questions = generateQuestions(CHOOSE_ANSWER_EXERCISE, { instrument: 'piano', seed: 5 });
    const answers = new Set<string>();
    for (const question of questions) {
      if (question.kind !== 'choose-answer') throw new Error('wrong kind');
      const [first, second] = question.stimulusMidis;
      const distance = Math.abs(second - first);
      expect(distance).toBeGreaterThanOrEqual(2);
      expect(distance).toBeLessThanOrEqual(7);
      expect(Math.min(first, second)).toBeGreaterThanOrEqual(55);
      expect(Math.max(first, second)).toBeLessThanOrEqual(79);
      expect(question.correctOption).toBe(second > first ? 'up' : 'down');
      answers.add(question.correctOption);
    }
    expect(answers).toEqual(new Set(['up', 'down']));
  });

  it('rejects kinds that are not part of Phase 0', () => {
    expect(() =>
      generateQuestions(
        {
          ...PLAY_NOTE_EXERCISE,
          kind: 'play-chord',
          chords: ['C'],
        } as never,
        { instrument: 'guitar', seed: 1 },
      ),
    ).toThrow(/not part of Phase 0/);
  });
});
