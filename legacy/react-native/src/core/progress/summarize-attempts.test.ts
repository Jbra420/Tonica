import { summarizeAttempts } from './summarize-attempts';

const NOW = new Date(2026, 11, 7, 12, 0).getTime();
const DAY = 24 * 60 * 60 * 1000;

function attempt(exerciseId: string, isCorrect: boolean, daysAgo = 0) {
  return { exerciseId, isCorrect, createdAtMs: NOW - daysAgo * DAY };
}

describe('summarizeAttempts', () => {
  it('is all zeros without attempts', () => {
    expect(summarizeAttempts([], NOW)).toEqual({
      total: { attemptCount: 0, correctCount: 0, accuracy: 0 },
      byExercise: {},
      todayCount: 0,
      streakDays: 0,
    });
  });

  it('counts accuracy per exercise and in total', () => {
    const summary = summarizeAttempts(
      [attempt('a', true), attempt('a', false), attempt('b', true), attempt('b', true)],
      NOW,
    );
    expect(summary.total).toEqual({ attemptCount: 4, correctCount: 3, accuracy: 0.75 });
    expect(summary.byExercise.a).toEqual({ attemptCount: 2, correctCount: 1, accuracy: 0.5 });
    expect(summary.todayCount).toBe(4);
  });

  it('computes the streak of consecutive days', () => {
    expect(summarizeAttempts([attempt('a', true, 0), attempt('a', true, 1)], NOW).streakDays).toBe(
      2,
    );
    // Yesterday and the day before still count if nothing was played today yet.
    expect(summarizeAttempts([attempt('a', true, 1), attempt('a', true, 2)], NOW).streakDays).toBe(
      2,
    );
    expect(summarizeAttempts([attempt('a', true, 0), attempt('a', true, 2)], NOW).streakDays).toBe(
      1,
    );
    expect(summarizeAttempts([attempt('a', true, 3)], NOW).streakDays).toBe(0);
  });
});
