/**
 * The subset of expo-sqlite's SQLiteDatabase that the repositories use. Keeping
 * it small lets tests run the same SQL on Node's built-in SQLite.
 */
export type SqlValue = string | number | null;

export type SqlDatabase = {
  execAsync(source: string): Promise<void>;
  runAsync(source: string, params: SqlValue[]): Promise<unknown>;
  getFirstAsync<T>(source: string, params: SqlValue[]): Promise<T | null>;
  getAllAsync<T>(source: string, params: SqlValue[]): Promise<T[]>;
};
