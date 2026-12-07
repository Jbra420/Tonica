import type { ExerciseDefinition, NoteEvent } from '../schemas';
import { isSamePitchClass } from '../music';
import type { Question } from './question';

export type AttemptResponse =
  { kind: 'note'; note: NoteEvent } | { kind: 'option'; option: string };

export type AttemptEvaluation = {
  isCorrect: boolean;
  expectedMidi?: number;
  receivedMidi?: number;
  offsetCents?: number;
  correctOption?: string;
  chosenOption?: string;
};

/** Pure decision: is this response a correct answer to this question? */
export function evaluateAttempt(
  definition: ExerciseDefinition,
  question: Question,
  response: AttemptResponse,
): AttemptEvaluation {
  if (definition.kind === 'play-note' && question.kind === 'play-note') {
    if (response.kind !== 'note') throw new Error('play-note expects a note response');
    const { note } = response;
    const isRightNote = definition.isOctaveIgnored
      ? isSamePitchClass(note.midi, question.targetMidi)
      : note.midi === question.targetMidi;
    const isInTune = Math.abs(note.offsetCents) <= definition.toleranceCents;
    return {
      isCorrect: isRightNote && isInTune,
      expectedMidi: question.targetMidi,
      receivedMidi: note.midi,
      offsetCents: note.offsetCents,
    };
  }
  if (definition.kind === 'choose-answer' && question.kind === 'choose-answer') {
    if (response.kind !== 'option') throw new Error('choose-answer expects an option response');
    return {
      isCorrect: response.option === question.correctOption,
      correctOption: question.correctOption,
      chosenOption: response.option,
    };
  }
  throw new Error(`Cannot evaluate a ${question.kind} question for a ${definition.kind} exercise`);
}
