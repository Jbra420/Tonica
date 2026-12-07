import type { NoteEvent } from '../schemas';
import type { ChooseAnswerQuestion } from './question';
import { evaluateAttempt } from './evaluate-attempt';
import { CHOOSE_ANSWER_EXERCISE, PLAY_NOTE_EXERCISE } from './test-fixtures';

function note(midi: number, offsetCents = 0, source: NoteEvent['source'] = 'mic'): NoteEvent {
  return { midi, offsetCents, confidence: 0.95, source, timestampMs: 0 };
}

const PLAY_NOTE_QUESTION = { kind: 'play-note', targetMidi: 60 } as const;

describe('evaluateAttempt: play-note', () => {
  it('accepts the right note within the tolerance', () => {
    const result = evaluateAttempt(PLAY_NOTE_EXERCISE, PLAY_NOTE_QUESTION, {
      kind: 'note',
      note: note(60, -12),
    });
    expect(result).toEqual({
      isCorrect: true,
      expectedMidi: 60,
      receivedMidi: 60,
      offsetCents: -12,
    });
  });

  it('rejects a wrong note, a wrong octave and an out-of-tune note', () => {
    for (const received of [note(61), note(72), note(60, 45)]) {
      expect(
        evaluateAttempt(PLAY_NOTE_EXERCISE, PLAY_NOTE_QUESTION, { kind: 'note', note: received })
          .isCorrect,
      ).toBe(false);
    }
  });

  it('accepts another octave when the exercise ignores octaves', () => {
    const exercise = { ...PLAY_NOTE_EXERCISE, isOctaveIgnored: true };
    expect(
      evaluateAttempt(exercise, PLAY_NOTE_QUESTION, { kind: 'note', note: note(48) }).isCorrect,
    ).toBe(true);
  });

  it('treats midi and touch notes the same way as mic notes', () => {
    for (const source of ['midi', 'touch'] as const) {
      expect(
        evaluateAttempt(PLAY_NOTE_EXERCISE, PLAY_NOTE_QUESTION, {
          kind: 'note',
          note: note(60, 0, source),
        }).isCorrect,
      ).toBe(true);
    }
  });

  it('throws on a response of the wrong kind', () => {
    expect(() =>
      evaluateAttempt(PLAY_NOTE_EXERCISE, PLAY_NOTE_QUESTION, { kind: 'option', option: 'up' }),
    ).toThrow();
  });
});

describe('evaluateAttempt: choose-answer', () => {
  const question: ChooseAnswerQuestion = {
    kind: 'choose-answer',
    stimulusMidis: [60, 64],
    options: ['up', 'down'],
    correctOption: 'up',
  };

  it('compares the chosen option with the correct one', () => {
    expect(
      evaluateAttempt(CHOOSE_ANSWER_EXERCISE, question, {
        kind: 'option',
        option: 'up',
      }),
    ).toEqual({ isCorrect: true, correctOption: 'up', chosenOption: 'up' });
    expect(
      evaluateAttempt(CHOOSE_ANSWER_EXERCISE, question, {
        kind: 'option',
        option: 'down',
      }).isCorrect,
    ).toBe(false);
  });

  it('throws when the question does not match the exercise', () => {
    expect(() =>
      evaluateAttempt(CHOOSE_ANSWER_EXERCISE, PLAY_NOTE_QUESTION, { kind: 'option', option: 'up' }),
    ).toThrow(/Cannot evaluate/);
    expect(() =>
      evaluateAttempt(CHOOSE_ANSWER_EXERCISE, question, {
        kind: 'note',
        note: note(60),
      }),
    ).toThrow();
  });
});
