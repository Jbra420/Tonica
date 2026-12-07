import { openDatabaseAsync } from 'expo-sqlite';

import { migrateDatabase } from './migrations';
import type { SqlDatabase } from './sql-database';

const DATABASE_NAME = 'tonica.db';

let opening: Promise<SqlDatabase> | null = null;

/** The app's single local database, opened and migrated on first use. */
export function getDatabase(): Promise<SqlDatabase> {
  opening ??= (async () => {
    const db = await openDatabaseAsync(DATABASE_NAME);
    await migrateDatabase(db);
    return db;
  })();
  return opening;
}
