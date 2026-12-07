import type { SqlDatabase } from './sql-database';

/** Ordered schema changes. Never edit a released migration; add a new one. */
export const MIGRATIONS: readonly { version: number; sql: string }[] = [
  {
    version: 1,
    sql: `
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        instrument TEXT NOT NULL,
        level TEXT NOT NULL,
        noise_floor_db REAL,
        created_at_ms INTEGER NOT NULL
      );
      CREATE TABLE attempt (
        id TEXT PRIMARY KEY NOT NULL,
        exercise_id TEXT NOT NULL,
        kind TEXT NOT NULL,
        instrument TEXT NOT NULL,
        is_correct INTEGER NOT NULL,
        source TEXT,
        expected_midi INTEGER,
        received_midi INTEGER,
        offset_cents REAL,
        correct_option TEXT,
        chosen_option TEXT,
        response_time_ms REAL NOT NULL,
        created_at_ms INTEGER NOT NULL
      );
      CREATE INDEX attempt_created_at_ms ON attempt (created_at_ms);
    `,
  },
];

/** Applies pending migrations, tracked with PRAGMA user_version. Returns the new version. */
export async function migrateDatabase(db: SqlDatabase): Promise<number> {
  const row = await db.getFirstAsync<{ user_version: number }>('PRAGMA user_version', []);
  let version = row?.user_version ?? 0;
  for (const migration of MIGRATIONS) {
    if (migration.version <= version) continue;
    await db.execAsync(
      `BEGIN; ${migration.sql} PRAGMA user_version = ${migration.version}; COMMIT;`,
    );
    version = migration.version;
  }
  return version;
}
