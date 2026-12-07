import { z } from 'zod';

import { InstrumentSchema } from './profile';

/** `category.kebab-name`, e.g. `ear.note-catch`. */
export const EXERCISE_ID_PATTERN = /^[a-z]+\.[a-z0-9]+(-[a-z0-9]+)*$/;

const MidiSchema = z.number().int().min(0).max(127);

export const MidiRangeSchema = z
  .object({ lowMidi: MidiSchema, highMidi: MidiSchema })
  .refine((range) => range.lowMidi <= range.highMidi, {
    message: 'lowMidi must be <= highMidi',
  });
export type MidiRange = z.infer<typeof MidiRangeSchema>;

export const StimulusSchema = z.enum(['sound', 'visual', 'sound-and-visual']);
export type Stimulus = z.infer<typeof StimulusSchema>;

const BaseExerciseSchema = z.object({
  id: z.string().regex(EXERCISE_ID_PATTERN),
  version: z.literal(1),
  /** i18n key of the visible title, e.g. `exercise.note-catch.title`. */
  titleKey: z.string().min(1),
  /** Optional per-instrument title (e.g. "Encuentra la tecla" for piano). */
  titleKeyByInstrument: z.partialRecord(InstrumentSchema, z.string().min(1)).optional(),
  /** i18n key of the short instructions shown before starting. */
  instructionsKey: z.string().min(1),
  instruments: z.array(InstrumentSchema).min(1),
  questionCount: z.number().int().min(1).max(50),
});

/** Play the note you hear or see ("Atrapa la nota" / "Encuentra la tecla"). */
export const PlayNoteExerciseSchema = BaseExerciseSchema.extend({
  kind: z.literal('play-note'),
  stimulus: StimulusSchema,
  /** Range of target notes per instrument. Every listed instrument needs one. */
  noteRanges: z.partialRecord(InstrumentSchema, MidiRangeSchema),
  /** Accept the right note in any octave (useful for octave errors from the mic). */
  isOctaveIgnored: z.boolean(),
  /** Max deviation accepted for mic input. MIDI and touch are always 0. */
  toleranceCents: z.number().min(0).max(50),
});

/** Pick one of a few answers after a stimulus ("¿Sube o baja?"). */
export const ChooseAnswerExerciseSchema = BaseExerciseSchema.extend({
  kind: z.literal('choose-answer'),
  question: z.object({
    type: z.literal('pitch-direction'),
    range: MidiRangeSchema,
    minIntervalSemitones: z.number().int().min(1).max(24),
    maxIntervalSemitones: z.number().int().min(1).max(24),
  }),
});

/** Play notes in order. Defined now, evaluated in a later phase. */
export const PlaySequenceExerciseSchema = BaseExerciseSchema.extend({
  kind: z.literal('play-sequence'),
  stimulus: StimulusSchema,
  noteRanges: z.partialRecord(InstrumentSchema, MidiRangeSchema),
  sequenceLength: z.number().int().min(2).max(16),
});

/** Play a chord. Defined now, evaluated in a later phase. */
export const PlayChordExerciseSchema = BaseExerciseSchema.extend({
  kind: z.literal('play-chord'),
  /** Chord symbols understood by tonal, e.g. `C`, `Am`, `G7`. */
  chords: z.array(z.string().min(1)).min(1),
});

export const ExerciseDefinitionSchema = z
  .discriminatedUnion('kind', [
    PlayNoteExerciseSchema,
    ChooseAnswerExerciseSchema,
    PlaySequenceExerciseSchema,
    PlayChordExerciseSchema,
  ])
  .superRefine((exercise, ctx) => {
    if (exercise.kind !== 'play-note' && exercise.kind !== 'play-sequence') return;
    for (const instrument of exercise.instruments) {
      if (!exercise.noteRanges[instrument]) {
        ctx.addIssue({
          code: 'custom',
          path: ['noteRanges', instrument],
          message: `Missing note range for ${instrument}`,
        });
      }
    }
  });

export type ExerciseDefinition = z.infer<typeof ExerciseDefinitionSchema>;
export type ExerciseKind = ExerciseDefinition['kind'];
export type PlayNoteExercise = z.infer<typeof PlayNoteExerciseSchema>;
export type ChooseAnswerExercise = z.infer<typeof ChooseAnswerExerciseSchema>;
