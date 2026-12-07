import type { ChooseAnswerExercise, PlayNoteExercise } from '../schemas';

export const PLAY_NOTE_EXERCISE: PlayNoteExercise = {
  id: 'ear.note-catch',
  version: 1,
  titleKey: 'exercise.note-catch.title',
  instructionsKey: 'exercise.note-catch.instructions',
  instruments: ['guitar', 'piano'],
  questionCount: 10,
  kind: 'play-note',
  stimulus: 'sound',
  noteRanges: { guitar: { lowMidi: 40, highMidi: 64 }, piano: { lowMidi: 60, highMidi: 72 } },
  isOctaveIgnored: false,
  toleranceCents: 30,
};

export const CHOOSE_ANSWER_EXERCISE: ChooseAnswerExercise = {
  id: 'ear.pitch-direction',
  version: 1,
  titleKey: 'exercise.pitch-direction.title',
  instructionsKey: 'exercise.pitch-direction.instructions',
  instruments: ['guitar', 'piano'],
  questionCount: 10,
  kind: 'choose-answer',
  question: {
    type: 'pitch-direction',
    range: { lowMidi: 55, highMidi: 79 },
    minIntervalSemitones: 2,
    maxIntervalSemitones: 7,
  },
};
