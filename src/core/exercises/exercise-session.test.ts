import type { NoteEvent } from '../schemas';
import {
  answerQuestion,
  getCurrentQuestion,
  goToNextQuestion,
  openAnswers,
  startSession,
} from './exercise-session';
import { generateQuestions } from './generate-questions';
import { CHOOSE_ANSWER_EXERCISE, PLAY_NOTE_EXERCISE } from './test-fixtures';

function note(midi: number, source: NoteEvent['source'] = 'touch'): NoteEvent {
  return { midi, offsetCents: 0, confidence: 1, source, timestampMs: 0 };
}

describe('exercise session', () => {
  const definition = { ...PLAY_NOTE_EXERCISE, questionCount: 2 };
  const questions = generateQuestions(definition, { instrument: 'piano', seed: 3 });

  it('runs present -> answer -> feedback -> next until finished', () => {
    let session = startSession(definition, 'piano', questions);
    expect(session.phase).toBe('presenting');

    for (const question of questions) {
      if (question.kind !== 'play-note') throw new Error('wrong kind');
      session = openAnswers(session, 1000);
      expect(session.phase).toBe('answering');
      const { session: answered, attempt } = answerQuestion(
        session,
        { kind: 'note', note: note(question.targetMidi, 'midi') },
        1400,
      );
      expect(attempt).toMatchObject({
        exerciseId: 'ear.note-catch',
        kind: 'play-note',
        instrument: 'piano',
        isCorrect: true,
        source: 'midi',
        expectedMidi: question.targetMidi,
        receivedMidi: question.targetMidi,
        responseTimeMs: 400,
      });
      expect(answered.phase).toBe('feedback');
      session = goToNextQuestion(answered);
    }
    expect(session.phase).toBe('finished');
    expect(session.correctCount).toBe(2);
    expect(getCurrentQuestion(session)).toBeNull();
  });

  it('ignores answers before the answer window opens or in the wrong phase', () => {
    const session = startSession(definition, 'piano', questions);
    expect(answerQuestion(session, { kind: 'note', note: note(60) }, 0).attempt).toBeNull();
    const open = openAnswers(session, 2000);
    expect(answerQuestion(open, { kind: 'note', note: note(60) }, 1999).attempt).toBeNull();
    expect(goToNextQuestion(open)).toBe(open);
    expect(openAnswers(open, 5)).toBe(open);
  });

  it('records choose-answer attempts without a note source', () => {
    const chooseQuestions = generateQuestions(CHOOSE_ANSWER_EXERCISE, {
      instrument: 'guitar',
      seed: 1,
    });
    const session = openAnswers(startSession(CHOOSE_ANSWER_EXERCISE, 'guitar', chooseQuestions), 0);
    const { attempt, session: next } = answerQuestion(
      session,
      { kind: 'option', option: 'up' },
      10,
    );
    expect(attempt?.source).toBeUndefined();
    expect(attempt?.chosenOption).toBe('up');
    expect(next.correctCount).toBe(attempt?.isCorrect ? 1 : 0);
  });

  it('finishes immediately with no questions', () => {
    expect(startSession(definition, 'piano', []).phase).toBe('finished');
  });
});
