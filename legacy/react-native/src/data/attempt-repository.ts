import { AttemptSchema, type Attempt } from '@/core/schemas';

import type { SqlDatabase } from './sql-database';

type AttemptRow = {
  id: string;
  exercise_id: string;
  kind: string;
  instrument: string;
  is_correct: number;
  source: string | null;
  expected_midi: number | null;
  received_midi: number | null;
  offset_cents: number | null;
  correct_option: string | null;
  chosen_option: string | null;
  response_time_ms: number;
  created_at_ms: number;
};

function createAttemptId(): string {
  const random = globalThis.crypto?.randomUUID?.();
  return random ?? `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
}

/** Saves one answered question (RF-08) and returns it with its new id. */
export async function insertAttempt(
  db: SqlDatabase,
  attempt: Omit<Attempt, 'id'>,
): Promise<Attempt> {
  const valid = AttemptSchema.parse({ ...attempt, id: createAttemptId() });
  await db.runAsync(
    `INSERT INTO attempt (id, exercise_id, kind, instrument, is_correct, source, expected_midi,
       received_midi, offset_cents, correct_option, chosen_option, response_time_ms, created_at_ms)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      valid.id,
      valid.exerciseId,
      valid.kind,
      valid.instrument,
      valid.isCorrect ? 1 : 0,
      valid.source ?? null,
      valid.expectedMidi ?? null,
      valid.receivedMidi ?? null,
      valid.offsetCents ?? null,
      valid.correctOption ?? null,
      valid.chosenOption ?? null,
      valid.responseTimeMs,
      valid.createdAtMs,
    ],
  );
  return valid;
}

/** Every saved attempt, oldest first. */
export async function listAttempts(db: SqlDatabase): Promise<Attempt[]> {
  const rows = await db.getAllAsync<AttemptRow>(
    'SELECT * FROM attempt ORDER BY created_at_ms ASC',
    [],
  );
  return rows.map((row) =>
    AttemptSchema.parse({
      id: row.id,
      exerciseId: row.exercise_id,
      kind: row.kind,
      instrument: row.instrument,
      isCorrect: row.is_correct === 1,
      source: row.source ?? undefined,
      expectedMidi: row.expected_midi ?? undefined,
      receivedMidi: row.received_midi ?? undefined,
      offsetCents: row.offset_cents ?? undefined,
      correctOption: row.correct_option ?? undefined,
      chosenOption: row.chosen_option ?? undefined,
      responseTimeMs: row.response_time_ms,
      createdAtMs: row.created_at_ms,
    }),
  );
}
