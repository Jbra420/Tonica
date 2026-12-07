import type {
  ChooseAnswerExercise,
  ExerciseDefinition,
  Instrument,
  PlayNoteExercise,
} from '../schemas';
import { findPitchDirection } from '../music';
import { createRandomSource, pickInteger, type RandomSource } from './random';
import type { ChooseAnswerQuestion, PlayNoteQuestion, Question } from './question';

export type GenerateQuestionsOptions = {
  instrument: Instrument;
  seed: number;
};

/** Builds the questions of a session. Same definition + options => same questions. */
export function generateQuestions(
  definition: ExerciseDefinition,
  options: GenerateQuestionsOptions,
): Question[] {
  const random = createRandomSource(options.seed);
  switch (definition.kind) {
    case 'play-note':
      return generatePlayNoteQuestions(definition, options.instrument, random);
    case 'choose-answer':
      return generateChooseAnswerQuestions(definition, random);
    default:
      throw new Error(`Question generation for "${definition.kind}" is not part of Phase 0`);
  }
}

function generatePlayNoteQuestions(
  definition: PlayNoteExercise,
  instrument: Instrument,
  random: RandomSource,
): PlayNoteQuestion[] {
  const range = definition.noteRanges[instrument];
  if (!range) throw new Error(`Exercise ${definition.id} has no note range for ${instrument}`);
  const questions: PlayNoteQuestion[] = [];
  let previousMidi: number | undefined;
  while (questions.length < definition.questionCount) {
    const targetMidi = pickInteger(random, range.lowMidi, range.highMidi);
    // Avoid asking the same note twice in a row when the range allows it.
    if (targetMidi === previousMidi && range.lowMidi !== range.highMidi) continue;
    questions.push({ kind: 'play-note', targetMidi });
    previousMidi = targetMidi;
  }
  return questions;
}

function generateChooseAnswerQuestions(
  definition: ChooseAnswerExercise,
  random: RandomSource,
): ChooseAnswerQuestion[] {
  const { range, minIntervalSemitones, maxIntervalSemitones } = definition.question;
  const questions: ChooseAnswerQuestion[] = [];
  while (questions.length < definition.questionCount) {
    const firstMidi = pickInteger(random, range.lowMidi, range.highMidi);
    const semitones = pickInteger(random, minIntervalSemitones, maxIntervalSemitones);
    const isUp = random() < 0.5;
    const secondMidi = firstMidi + (isUp ? semitones : -semitones);
    if (secondMidi < range.lowMidi || secondMidi > range.highMidi) continue;
    questions.push({
      kind: 'choose-answer',
      stimulusMidis: [firstMidi, secondMidi],
      options: ['up', 'down'],
      correctOption: findPitchDirection(firstMidi, secondMidi),
    });
  }
  return questions;
}
