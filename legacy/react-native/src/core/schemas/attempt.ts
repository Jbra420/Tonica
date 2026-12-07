import { z } from 'zod';

import { NoteSourceSchema } from './note-event';
import { InstrumentSchema } from './profile';

/** One answered question. Saved locally (RF-08); stats are computed from these rows. */
export const AttemptSchema = z.object({
  id: z.string().min(1),
  exerciseId: z.string().min(1),
  kind: z.enum(['play-note', 'choose-answer', 'play-sequence', 'play-chord']),
  instrument: InstrumentSchema,
  isCorrect: z.boolean(),
  /** Absent for answers given with on-screen buttons. */
  source: NoteSourceSchema.optional(),
  expectedMidi: z.number().int().min(0).max(127).optional(),
  receivedMidi: z.number().int().min(0).max(127).optional(),
  offsetCents: z.number().optional(),
  correctOption: z.string().optional(),
  chosenOption: z.string().optional(),
  responseTimeMs: z.number().nonnegative(),
  createdAtMs: z.number().int().nonnegative(),
});
export type Attempt = z.infer<typeof AttemptSchema>;
