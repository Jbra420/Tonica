import { DatabaseSync } from 'node:sqlite';

import type { SqlDatabase, SqlValue } from './sql-database';

/** In-memory SQLite (Node's built-in) behind the same interface as expo-sqlite. Tests only. */
export function createTestDatabase(): SqlDatabase {
  const db = new DatabaseSync(':memory:');
  return {
    async execAsync(source) {
      db.exec(source);
    },
    async runAsync(source, params: SqlValue[]) {
      return db.prepare(source).run(...params);
    },
    async getFirstAsync<T>(source: string, params: SqlValue[]) {
      return (db.prepare(source).get(...params) as T | undefined) ?? null;
    },
    async getAllAsync<T>(source: string, params: SqlValue[]) {
      return db.prepare(source).all(...params) as T[];
    },
  };
}
