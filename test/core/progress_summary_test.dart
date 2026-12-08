import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/progress/progress_summary.dart';

void main() {
  final now = DateTime(2026, 12, 7, 18);

  Attempt at(
    DateTime time, {
    bool isCorrect = true,
    String id = 'ear.note-catch',
  }) => Attempt(
    exerciseId: id,
    kind: ExerciseKind.playNote,
    instrument: Instrument.piano,
    isCorrect: isCorrect,
    responseTimeMs: 900,
    createdAtMs: time.millisecondsSinceEpoch,
  );

  test('no attempts: level 1, nothing today, no streak', () {
    final s = summarizeProgress([], now);
    expect(s.totalXp, 0);
    expect(s.level, 1);
    expect(s.dayStreak, 0);
    expect(s.levelProgress, 0);
  });

  test('XP replays streaks like the game awarded them', () {
    final t = now.subtract(const Duration(minutes: 10));
    final s = summarizeProgress([
      at(t), // 10
      at(t.add(const Duration(seconds: 5))), // 12
      at(t.add(const Duration(seconds: 10)), isCorrect: false), // 0
      at(t.add(const Duration(seconds: 15))), // 10
      // Another exercise starts a new streak.
      at(t.add(const Duration(seconds: 20)), id: 'ear.pitch-direction'), // 10
    ], now);
    expect(s.totalXp, 42);
    expect(s.todayXp, 42);
    expect(s.todayAnswers, 5);
    expect(s.todayCorrect, 4);
  });

  test('a pause of more than 30 minutes breaks the streak', () {
    final t = now.subtract(const Duration(hours: 2));
    final s = summarizeProgress([
      at(t),
      at(t.add(const Duration(minutes: 31))),
    ], now);
    expect(s.totalXp, 20);
  });

  test('levels grow by 100 XP more each time', () {
    expect([for (var l = 1; l <= 4; l++) xpForLevel(l)], [0, 100, 300, 600]);
    final many = [
      for (var i = 0; i < 30; i++)
        at(now.subtract(Duration(minutes: 40 * (30 - i)))),
    ];
    final s = summarizeProgress(many, now);
    expect(s.totalXp, 300);
    expect(s.level, 3);
    expect(s.levelProgress, 0);
  });

  group('flexible day streak (RF-10)', () {
    // 2026-12-07 is a Monday; 2026-12-11 is the Friday of that week.
    final friday = DateTime(2026, 12, 11, 18);
    Attempt on(int month, int day) => at(DateTime(2026, month, day, 12));
    ProgressSummary streakOn(List<Attempt> attempts, DateTime now) =>
        summarizeProgress(attempts, now);

    test('counts consecutive days ending today or yesterday', () {
      expect(streakOn([on(12, 8), on(12, 9), on(12, 10)], friday).dayStreak, 3);
      expect(
        streakOn([on(12, 9), on(12, 10), on(12, 11)], friday).dayStreak,
        3,
      );
    });

    test('up to two missed days a week keep the streak', () {
      // Mon, Wed, Fri: Tue and Thu are rest days.
      final s = streakOn([on(12, 7), on(12, 9), on(12, 11)], friday);
      expect(s.dayStreak, 3);
      expect(s.restDaysLeftThisWeek, 0);
    });

    test('a third missed day in the same week breaks it', () {
      // Mon practiced; Tue, Wed, Thu missed.
      expect(streakOn([on(12, 7)], friday).dayStreak, 0);
      // Days after the break still form a new streak.
      expect(streakOn([on(12, 7), on(12, 11)], friday).dayStreak, 1);
    });

    test('rest days are counted per week, Monday to Sunday', () {
      // Missed Sat 5 and Sun 6 (last week) and Tue 8 (this week).
      final s = streakOn([
        on(12, 3),
        on(12, 4),
        on(12, 7),
        on(12, 9),
        on(12, 10),
      ], friday);
      expect(s.dayStreak, 5);
      expect(s.restDaysLeftThisWeek, 1);
    });

    test('today does not count as missed before it ends', () {
      final s = streakOn([on(12, 9), on(12, 10)], friday);
      expect(s.dayStreak, 2);
      expect(s.restDaysLeftThisWeek, restDaysPerWeek);
    });

    test('no practice: no streak and every rest day free', () {
      final s = streakOn([], friday);
      expect(s.dayStreak, 0);
      expect(s.restDaysLeftThisWeek, restDaysPerWeek);
    });
  });

  test('the daily goal fills up and caps at 1', () {
    final today = [
      for (var i = 0; i < 20; i++) at(now.subtract(Duration(seconds: 100 - i))),
    ];
    expect(summarizeProgress(today, now).dailyGoalProgress, 1);
  });
}
