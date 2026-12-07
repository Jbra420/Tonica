import { CHOOSE_ANSWER_EXERCISE, PLAY_NOTE_EXERCISE } from '../exercises/test-fixtures';
import { AttemptSchema, ExerciseDefinitionSchema, NoteEventSchema, ProfileSchema } from './index';

describe('NoteEventSchema', () => {
  const valid = { midi: 60, offsetCents: -3.2, confidence: 0.9, source: 'mic', timestampMs: 10 };

  it('accepts a valid event', () => {
    expect(NoteEventSchema.parse(valid)).toEqual(valid);
  });

  it.each([
    { midi: 128 },
    { midi: 60.5 },
    { confidence: 1.2 },
    { source: 'keyboard' },
    { offsetCents: 80 },
  ])('rejects %o', (override) => {
    expect(NoteEventSchema.safeParse({ ...valid, ...override }).success).toBe(false);
  });
});

describe('ExerciseDefinitionSchema', () => {
  it('accepts the play-note and choose-answer fixtures', () => {
    expect(ExerciseDefinitionSchema.parse(PLAY_NOTE_EXERCISE)).toEqual(PLAY_NOTE_EXERCISE);
    expect(ExerciseDefinitionSchema.parse(CHOOSE_ANSWER_EXERCISE)).toEqual(CHOOSE_ANSWER_EXERCISE);
  });

  it('accepts play-sequence and play-chord definitions', () => {
    const base = {
      version: 1,
      titleKey: 'x.title',
      instructionsKey: 'x.instructions',
      instruments: ['piano'],
      questionCount: 3,
    };
    expect(
      ExerciseDefinitionSchema.safeParse({
        ...base,
        id: 'ear.melody',
        kind: 'play-sequence',
        stimulus: 'sound',
        noteRanges: { piano: { lowMidi: 60, highMidi: 72 } },
        sequenceLength: 3,
      }).success,
    ).toBe(true);
    expect(
      ExerciseDefinitionSchema.safeParse({
        ...base,
        id: 'tech.chords',
        kind: 'play-chord',
        chords: ['C', 'G7'],
      }).success,
    ).toBe(true);
  });

  it('rejects bad ids, unknown kinds, inverted ranges and missing instrument ranges', () => {
    expect(
      ExerciseDefinitionSchema.safeParse({ ...PLAY_NOTE_EXERCISE, id: 'NoteCatch' }).success,
    ).toBe(false);
    expect(
      ExerciseDefinitionSchema.safeParse({ ...PLAY_NOTE_EXERCISE, kind: 'sing' }).success,
    ).toBe(false);
    expect(
      ExerciseDefinitionSchema.safeParse({
        ...PLAY_NOTE_EXERCISE,
        noteRanges: { guitar: { lowMidi: 70, highMidi: 60 }, piano: { lowMidi: 60, highMidi: 72 } },
      }).success,
    ).toBe(false);
    const missingPiano = ExerciseDefinitionSchema.safeParse({
      ...PLAY_NOTE_EXERCISE,
      noteRanges: { guitar: { lowMidi: 40, highMidi: 64 } },
    });
    expect(missingPiano.success).toBe(false);
    expect(missingPiano.error?.issues[0]?.path).toEqual(['noteRanges', 'piano']);
  });
});

describe('ProfileSchema and AttemptSchema', () => {
  it('accept valid rows and reject unknown values', () => {
    expect(
      ProfileSchema.safeParse({ instrument: 'piano', level: 'beginner', createdAtMs: 1 }).success,
    ).toBe(true);
    expect(
      ProfileSchema.safeParse({ instrument: 'violin', level: 'beginner', createdAtMs: 1 }).success,
    ).toBe(false);
    expect(
      AttemptSchema.safeParse({
        id: 'a1',
        exerciseId: 'ear.note-catch',
        kind: 'play-note',
        instrument: 'guitar',
        isCorrect: true,
        source: 'mic',
        expectedMidi: 40,
        receivedMidi: 40,
        offsetCents: 3,
        responseTimeMs: 900,
        createdAtMs: 1,
      }).success,
    ).toBe(true);
    expect(AttemptSchema.safeParse({ id: 'a1' }).success).toBe(false);
  });
});
