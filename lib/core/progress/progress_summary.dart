import 'dart:math';

import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/progress/session_score.dart';

/// XP a day should reach (about one 5-minute session).
const dailyGoalXp = 100;

/// Everything the home screen shows about progress, computed from the
/// saved attempts every time (CLAUDE.md: XP, level and streak are never
/// stored, so they can't drift out of sync with the history).
class ProgressSummary {
  const ProgressSummary({
    required this.totalXp,
    required this.level,
    required this.levelStartXp,
    required this.nextLevelXp,
    required this.todayXp,
    required this.dayStreak,
    required this.todayAnswers,
    required this.todayCorrect,
  });

  final int totalXp;

  /// Starts at 1.
  final int level;

  /// XP where [level] began and where the next one begins.
  final int levelStartXp;
  final int nextLevelXp;
  final int todayXp;

  /// Days in a row with practice, ending today or yesterday (a streak
  /// isn't lost until a whole day passes without playing).
  final int dayStreak;
  final int todayAnswers;
  final int todayCorrect;

  /// 0–1 progress inside the current level.
  double get levelProgress =>
      (totalXp - levelStartXp) / (nextLevelXp - levelStartXp);

  double get dailyGoalProgress => min(1, todayXp / dailyGoalXp);
}

/// XP needed to reach [level]: 0, 100, 300, 600, 1000… (each level asks
/// 100 more than the last).
int xpForLevel(int level) => 50 * (level - 1) * level;

/// Replays [attempts] (oldest first) to compute XP the same way the game
/// awarded it: a streak counts inside one exercise and breaks on a
/// mistake, on switching exercise or after 30 minutes away.
ProgressSummary summarizeProgress(List<Attempt> attempts, DateTime now) {
  const sessionGapMs = 30 * 60 * 1000;
  final today = _day(now);
  var totalXp = 0;
  var todayXp = 0;
  var todayAnswers = 0;
  var todayCorrect = 0;
  var streak = 0;
  Attempt? previous;
  final practiceDays = <DateTime>{};

  for (final attempt in attempts) {
    final isSameSession =
        previous != null &&
        previous.exerciseId == attempt.exerciseId &&
        attempt.createdAtMs - previous.createdAtMs <= sessionGapMs;
    if (!isSameSession) streak = 0;
    streak = attempt.isCorrect ? streak + 1 : 0;
    final xp = xpForAnswer(isCorrect: attempt.isCorrect, streak: streak);
    totalXp += xp;

    final day = _day(DateTime.fromMillisecondsSinceEpoch(attempt.createdAtMs));
    practiceDays.add(day);
    if (day == today) {
      todayXp += xp;
      todayAnswers++;
      if (attempt.isCorrect) todayCorrect++;
    }
    previous = attempt;
  }

  var level = 1;
  while (totalXp >= xpForLevel(level + 1)) {
    level++;
  }

  var dayStreak = 0;
  var day = practiceDays.contains(today) ? today : _previousDay(today);
  while (practiceDays.contains(day)) {
    dayStreak++;
    day = _previousDay(day);
  }

  return ProgressSummary(
    totalXp: totalXp,
    level: level,
    levelStartXp: xpForLevel(level),
    nextLevelXp: xpForLevel(level + 1),
    todayXp: todayXp,
    dayStreak: dayStreak,
    todayAnswers: todayAnswers,
    todayCorrect: todayCorrect,
  );
}

/// Local calendar day. Built from y/m/d (not by subtracting 24 h) so
/// daylight-saving changes never skip or repeat a day.
DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

DateTime _previousDay(DateTime day) =>
    DateTime(day.year, day.month, day.day - 1);
