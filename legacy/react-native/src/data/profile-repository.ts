import { ProfileSchema, type Profile } from '@/core/schemas';

import type { SqlDatabase } from './sql-database';

type ProfileRow = {
  instrument: string;
  level: string;
  noise_floor_db: number | null;
  created_at_ms: number;
};

export async function getProfile(db: SqlDatabase): Promise<Profile | null> {
  const row = await db.getFirstAsync<ProfileRow>(
    'SELECT instrument, level, noise_floor_db, created_at_ms FROM profile WHERE id = 1',
    [],
  );
  if (!row) return null;
  return ProfileSchema.parse({
    instrument: row.instrument,
    level: row.level,
    noiseFloorDb: row.noise_floor_db ?? undefined,
    createdAtMs: row.created_at_ms,
  });
}

/** Creates or replaces the single local profile. */
export async function saveProfile(db: SqlDatabase, profile: Profile): Promise<void> {
  const valid = ProfileSchema.parse(profile);
  await db.runAsync(
    `INSERT INTO profile (id, instrument, level, noise_floor_db, created_at_ms)
     VALUES (1, ?, ?, ?, ?)
     ON CONFLICT (id) DO UPDATE SET
       instrument = excluded.instrument,
       level = excluded.level,
       noise_floor_db = excluded.noise_floor_db`,
    [valid.instrument, valid.level, valid.noiseFloorDb ?? null, valid.createdAtMs],
  );
}
