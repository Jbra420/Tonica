export type PlayNoteQuestion = {
  kind: 'play-note';
  targetMidi: number;
};

export type ChooseAnswerQuestion = {
  kind: 'choose-answer';
  /** Notes played as the stimulus, in order. */
  stimulusMidis: number[];
  /** Option ids; the UI shows them with i18n keys `exercise.option.<id>`. */
  options: string[];
  correctOption: string;
};

export type Question = PlayNoteQuestion | ChooseAnswerQuestion;
