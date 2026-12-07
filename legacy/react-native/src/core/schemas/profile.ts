import { z } from 'zod';

export const INSTRUMENTS = ['guitar', 'piano'] as const;
export const InstrumentSchema = z.enum(INSTRUMENTS);
export type Instrument = z.infer<typeof InstrumentSchema>;

export const LEVELS = ['beginner', 'intermediate', 'advanced'] as const;
export const LevelSchema = z.enum(LEVELS);
export type Level = z.infer<typeof LevelSchema>;

/** The single local user. Created at the end of onboarding (RF-01). */
export const ProfileSchema = z.object({
  instrument: InstrumentSchema,
  level: LevelSchema,
  /** Background noise measured when the mic permission was granted (RF-02). */
  noiseFloorDb: z.number().max(0).optional(),
  createdAtMs: z.number().int().nonnegative(),
});
export type Profile = z.infer<typeof ProfileSchema>;
