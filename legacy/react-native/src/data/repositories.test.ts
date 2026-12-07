/**
 * @jest-environment node
 */
import type { Attempt } from '@/core/schemas';

import { insertAttempt, listAttempts } from './attempt-repository';
import { MIGRATIONS, migrateDatabase } from './migrations';
import { getProfile, saveProfile } from './profile-repository';
import { createTestDatabase } from './test-database';

const ATTEMPT: Omit<Attempt, 'id'> = {
  exerciseId: 'ear.note-catch',
  kind: 'play-note',
  instrument: 'guitar',
  isCorrect: true,
  source: 'mic',
  expectedMidi: 40,
  receivedMidi: 40,
  offsetCents: -3.5,
  responseTimeMs: 850,
  createdAtMs: 1_000,
};

async function createMigratedDatabase() {
  const db = createTestDatabase();
  await migrateDatabase(db);
  return db;
}

describe('migrations', () => {
  it('migrates an empty database to the latest version once', async () => {
    const db = createTestDatabase();
    const latest = MIGRATIONS[MIGRATIONS.length - 1].version;
    expect(await migrateDatabase(db)).toBe(latest);
    expect(await migrateDatabase(db)).toBe(latest);
    const tables = await db.getAllAsync<{ name: string }>(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
      [],
    );
    expect(tables.map((table) => table.name)).toEqual(['attempt', 'profile']);
  });
});

describe('profile repository', () => {
  it('returns null before onboarding and the saved profile after', async () => {
    const db = await createMigratedDatabase();
    expect(await getProfile(db)).toBeNull();
    await saveProfile(db, { instrument: 'guitar', level: 'beginner', createdAtMs: 5 });
    expect(await getProfile(db)).toEqual({
      instrument: 'guitar',
      level: 'beginner',
      createdAtMs: 5,
    });
  });

  it('keeps a single profile and updates it', async () => {
    const db = await createMigratedDatabase();
    await saveProfile(db, { instrument: 'guitar', level: 'beginner', createdAtMs: 5 });
    await saveProfile(db, {
      instrument: 'piano',
      level: 'advanced',
      noiseFloorDb: -55.5,
      createdAtMs: 9,
    });
    expect(await getProfile(db)).toEqual({
      instrument: 'piano',
      level: 'advanced',
      noiseFloorDb: -55.5,
      createdAtMs: 5,
    });
    const count = await db.getFirstAsync<{ n: number }>('SELECT COUNT(*) AS n FROM profile', []);
    expect(count?.n).toBe(1);
  });

  it('rejects invalid profiles before writing', async () => {
    const db = await createMigratedDatabase();
    await expect(
      saveProfile(db, { instrument: 'violin', level: 'beginner', createdAtMs: 1 } as never),
    ).rejects.toThrow();
  });
});

describe('attempt repository', () => {
  it('saves attempts with an id and reads them back in order', async () => {
    const db = await createMigratedDatabase();
    const first = await insertAttempt(db, ATTEMPT);
    await insertAttempt(db, {
      exerciseId: 'ear.pitch-direction',
      kind: 'choose-answer',
      instrument: 'piano',
      isCorrect: false,
      correctOption: 'up',
      chosenOption: 'down',
      responseTimeMs: 1200,
      createdAtMs: 2_000,
    });

    const attempts = await listAttempts(db);
    expect(first.id).toEqual(expect.any(String));
    expect(attempts).toHaveLength(2);
    expect(attempts[0]).toEqual(first);
    expect(attempts[1]).toMatchObject({ isCorrect: false, chosenOption: 'down' });
    expect(attempts[1].source).toBeUndefined();
  });
});
