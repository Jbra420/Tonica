import type { Attempt, ExerciseDefinition, Instrument, NoteSource } from '../schemas';
import { evaluateAttempt, type AttemptEvaluation, type AttemptResponse } from './evaluate-attempt';
import type { Question } from './question';

export type SessionPhase = 'presenting' | 'answering' | 'feedback' | 'finished';

export type ExerciseSession = {
  definition: ExerciseDefinition;
  instrument: Instrument;
  questions: Question[];
  index: number;
  phase: SessionPhase;
  /** Answers before this time are ignored (e.g. the mic hearing the stimulus). */
  answerOpensAtMs: number;
  lastEvaluation: AttemptEvaluation | null;
  correctCount: number;
};

export function startSession(
  definition: ExerciseDefinition,
  instrument: Instrument,
  questions: Question[],
): ExerciseSession {
  return {
    definition,
    instrument,
    questions,
    index: 0,
    phase: questions.length > 0 ? 'presenting' : 'finished',
    answerOpensAtMs: 0,
    lastEvaluation: null,
    correctCount: 0,
  };
}

export function getCurrentQuestion(session: ExerciseSession): Question | null {
  return session.questions[session.index] ?? null;
}

/** The stimulus was played; answers count from `answerOpensAtMs`. */
export function openAnswers(session: ExerciseSession, answerOpensAtMs: number): ExerciseSession {
  if (session.phase !== 'presenting') return session;
  return { ...session, phase: 'answering', answerOpensAtMs };
}

export type AnswerResult = {
  session: ExerciseSession;
  /** Null when the answer was ignored (wrong phase or too early). */
  attempt: Omit<Attempt, 'id'> | null;
};

/** Evaluates an answer and builds the attempt to save (RF-08). Pure. */
export function answerQuestion(
  session: ExerciseSession,
  response: AttemptResponse,
  answeredAtMs: number,
): AnswerResult {
  const question = getCurrentQuestion(session);
  if (session.phase !== 'answering' || !question || answeredAtMs < session.answerOpensAtMs) {
    return { session, attempt: null };
  }
  const evaluation = evaluateAttempt(session.definition, question, response);
  const source: NoteSource | undefined =
    response.kind === 'note' ? response.note.source : undefined;
  const attempt: Omit<Attempt, 'id'> = {
    exerciseId: session.definition.id,
    kind: session.definition.kind,
    instrument: session.instrument,
    isCorrect: evaluation.isCorrect,
    source,
    expectedMidi: evaluation.expectedMidi,
    receivedMidi: evaluation.receivedMidi,
    offsetCents: evaluation.offsetCents,
    correctOption: evaluation.correctOption,
    chosenOption: evaluation.chosenOption,
    responseTimeMs: Math.max(0, answeredAtMs - session.answerOpensAtMs),
    createdAtMs: Date.now(),
  };
  return {
    session: {
      ...session,
      phase: 'feedback',
      lastEvaluation: evaluation,
      correctCount: session.correctCount + (evaluation.isCorrect ? 1 : 0),
    },
    attempt,
  };
}

export function goToNextQuestion(session: ExerciseSession): ExerciseSession {
  if (session.phase !== 'feedback') return session;
  const index = session.index + 1;
  return {
    ...session,
    index,
    phase: index < session.questions.length ? 'presenting' : 'finished',
    lastEvaluation: null,
  };
}
