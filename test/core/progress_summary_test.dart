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

  test('day streak counts back from today or yesterday', () {
    DateTime daysAgo(int d) => DateTime(now.year, now.month, now.day - d, 12);
    expect(
      summarizeProgress([
        at(daysAgo(3)),
        at(daysAgo(2)),
        at(daysAgo(1)),
      ], now).dayStreak,
      3,
    );
    expect(
      summarizeProgress([
        at(daysAgo(2)),
        at(daysAgo(1)),
        at(daysAgo(0)),
      ], now).dayStreak,
      3,
    );
    // A whole day without practice resets it.
    expect(
      summarizeProgress([at(daysAgo(3)), at(daysAgo(2))], now).dayStreak,
      0,
    );
  });

  test('the daily goal fills up and caps at 1', () {
    final today = [
      for (var i = 0; i < 20; i++) at(now.subtract(Duration(seconds: 100 - i))),
    ];
    expect(summarizeProgress(today, now).dailyGoalProgress, 1);
  });
}
