import type { Attempt } from '../schemas';

export type ExerciseStats = { attemptCount: number; correctCount: number; accuracy: number };

export type ProgressSummary = {
  total: ExerciseStats;
  byExercise: Record<string, ExerciseStats>;
  todayCount: number;
  /** Consecutive days with at least one attempt, ending today or yesterday. */
  streakDays: number;
};

const DAY_MS = 24 * 60 * 60 * 1000;

function buildStats(attemptCount: number, correctCount: number): ExerciseStats {
  return { attemptCount, correctCount, accuracy: attemptCount ? correctCount / attemptCount : 0 };
}

/** Local calendar day as YYYY-MM-DD. */
function toDayKey(timeMs: number): string {
  const date = new Date(timeMs);
  return `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`;
}

/** Home screen numbers, computed from the saved attempts (never stored). */
export function summarizeAttempts(
  attempts: readonly Pick<Attempt, 'exerciseId' | 'isCorrect' | 'createdAtMs'>[],
  nowMs: number,
): ProgressSummary {
  const counts: Record<string, { attempts: number; correct: number }> = {};
  const activeDays = new Set<string>();
  const todayKey = toDayKey(nowMs);
  let correctTotal = 0;
  let todayCount = 0;

  for (const attempt of attempts) {
    const entry = (counts[attempt.exerciseId] ??= { attempts: 0, correct: 0 });
    entry.attempts += 1;
    if (attempt.isCorrect) {
      entry.correct += 1;
      correctTotal += 1;
    }
    const dayKey = toDayKey(attempt.createdAtMs);
    activeDays.add(dayKey);
    if (dayKey === todayKey) todayCount += 1;
  }

  let streakDays = 0;
  let cursorMs = activeDays.has(todayKey) ? nowMs : nowMs - DAY_MS;
  while (activeDays.has(toDayKey(cursorMs))) {
    streakDays += 1;
    cursorMs -= DAY_MS;
  }

  const byExercise: Record<string, ExerciseStats> = {};
  for (const [exerciseId, entry] of Object.entries(counts)) {
    byExercise[exerciseId] = buildStats(entry.attempts, entry.correct);
  }
  return { total: buildStats(attempts.length, correctTotal), byExercise, todayCount, streakDays };
}
