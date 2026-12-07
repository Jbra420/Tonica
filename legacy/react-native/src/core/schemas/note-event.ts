import { z } from 'zod';

export const NOTE_SOURCES = ['mic', 'midi', 'touch'] as const;
export const NoteSourceSchema = z.enum(NOTE_SOURCES);
export type NoteSource = z.infer<typeof NoteSourceSchema>;

/** Every note input (mic, MIDI, touch) becomes a NoteEvent published on the note bus. */
export const NoteEventSchema = z.object({
  midi: z.number().int().min(0).max(127),
  /** Deviation from `midi` in cents. Always 0 for midi and touch. */
  offsetCents: z.number().min(-50).max(50),
  confidence: z.number().min(0).max(1),
  velocity: z.number().int().min(0).max(127).optional(),
  source: NoteSourceSchema,
  timestampMs: z.number().nonnegative(),
});
export type NoteEvent = z.infer<typeof NoteEventSchema>;
