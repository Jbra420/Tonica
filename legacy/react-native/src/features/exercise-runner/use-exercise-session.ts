import { useCallback, useEffect, useRef, useState } from 'react';

import { playNote, playSequence } from '@/adapters/synth';
import { subscribeToNoteEvents } from '@/core/audio';
import {
  answerQuestion,
  generateQuestions,
  getCurrentQuestion,
  goToNextQuestion,
  openAnswers,
  startSession,
  type AttemptResponse,
  type ExerciseSession,
  type Question,
} from '@/core/exercises';
import type { Attempt, ExerciseDefinition, Instrument } from '@/core/schemas';

/** Pause after the stimulus before answers count, so the mic does not hear the app. */
const ANSWER_GUARD_MS = 250;
const NOTE_DURATION_MS = 700;
const FEEDBACK_MS = 1600;

export type AttemptListener = (attempt: Omit<Attempt, 'id'>) => void;

function playStimulus(question: Question): number {
  if (question.kind === 'play-note') {
    playNote(question.targetMidi, { durationMs: NOTE_DURATION_MS });
    return NOTE_DURATION_MS;
  }
  return playSequence(question.stimulusMidis, NOTE_DURATION_MS);
}

/** Plays the stimulus of a presenting session and opens answers once it ends. */
function presentQuestion(session: ExerciseSession): ExerciseSession {
  const question = getCurrentQuestion(session);
  if (session.phase !== 'presenting' || !question) return session;
  const durationMs = playStimulus(question);
  return openAnswers(session, performance.now() + durationMs + ANSWER_GUARD_MS);
}

/**
 * Drives one session: plays each stimulus, listens to the note bus (any source)
 * or to option buttons, evaluates with core and emits the attempt.
 */
export function useExerciseSession(
  definition: ExerciseDefinition,
  instrument: Instrument,
  onAttempt?: AttemptListener,
) {
  const [session, setSession] = useState<ExerciseSession | null>(null);
  const sessionRef = useRef<ExerciseSession | null>(null);
  const onAttemptRef = useRef(onAttempt);

  useEffect(() => {
    onAttemptRef.current = onAttempt;
  }, [onAttempt]);

  const commit = useCallback((next: ExerciseSession) => {
    sessionRef.current = next;
    setSession(next);
  }, []);

  const start = useCallback(() => {
    const questions = generateQuestions(definition, { instrument, seed: Date.now() });
    commit(presentQuestion(startSession(definition, instrument, questions)));
  }, [definition, instrument, commit]);

  const replay = useCallback(() => {
    const question = sessionRef.current && getCurrentQuestion(sessionRef.current);
    if (question) playStimulus(question);
  }, []);

  const answer = useCallback(
    (response: AttemptResponse) => {
      const current = sessionRef.current;
      if (!current) return;
      const result = answerQuestion(current, response, performance.now());
      if (!result.attempt) return;
      commit(result.session);
      onAttemptRef.current?.(result.attempt);
    },
    [commit],
  );

  // Answer play-note questions from the bus: mic, MIDI and touch look the same here.
  const isListening = session?.phase === 'answering' && definition.kind === 'play-note';
  useEffect(() => {
    if (!isListening) return;
    return subscribeToNoteEvents((note) => answer({ kind: 'note', note }));
  }, [isListening, answer]);

  // Feedback: move on to the next question after a moment.
  const isInFeedback = session?.phase === 'feedback';
  useEffect(() => {
    if (!isInFeedback) return;
    const timer = setTimeout(() => {
      if (sessionRef.current) commit(presentQuestion(goToNextQuestion(sessionRef.current)));
    }, FEEDBACK_MS);
    return () => clearTimeout(timer);
  }, [isInFeedback, commit]);

  return { session, start, replay, answer };
}
