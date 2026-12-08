import 'dart:math';

import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/progress/session_score.dart';

/// XP a day should reach (about one 5-minute session).
const dailyGoalXp = 100;

/// Days per week (Monday to Sunday) you can skip without losing the
/// streak (RF-10).
const restDaysPerWeek = 2;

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
    required this.restDaysLeftThisWeek,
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

  /// Days practiced in the current flexible streak (RF-10): up to
  /// [restDaysPerWeek] days without practice per week (Monday to Sunday)
  /// don't break it, a third one does. Rest days don't add to the count,
  /// and today doesn't count as a rest day until it is over.
  final int dayStreak;

  /// Rest days still free this week before the streak breaks.
  final int restDaysLeftThisWeek;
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

  final dayStreak = _flexibleStreak(practiceDays, today);

  return ProgressSummary(
    totalXp: totalXp,
    level: level,
    levelStartXp: xpForLevel(level),
    nextLevelXp: xpForLevel(level + 1),
    todayXp: todayXp,
    dayStreak: dayStreak.days,
    restDaysLeftThisWeek: dayStreak.restDaysLeft,
    todayAnswers: todayAnswers,
    todayCorrect: todayCorrect,
  );
}

/// Returns a record (Dart's lightweight tuple with named fields).
/// Walks back from yesterday (today only counts once played) and stops at
/// the first week with more than [restDaysPerWeek] missed days.
({int days, int restDaysLeft}) _flexibleStreak(
  Set<DateTime> practiceDays,
  DateTime today,
) {
  if (practiceDays.isEmpty) return (days: 0, restDaysLeft: restDaysPerWeek);
  final firstDay = practiceDays.reduce((a, b) => a.isBefore(b) ? a : b);
  final missedByWeek = <DateTime, int>{};
  var days = practiceDays.contains(today) ? 1 : 0;
  for (
    var day = _previousDay(today);
    !day.isBefore(firstDay);
    day = _previousDay(day)
  ) {
    if (practiceDays.contains(day)) {
      days++;
      continue;
    }
    final week = _weekStart(day);
    final missed = (missedByWeek[week] ?? 0) + 1;
    missedByWeek[week] = missed;
    if (missed > restDaysPerWeek) break;
  }
  final missedThisWeek = missedByWeek[_weekStart(today)] ?? 0;
  return (days: days, restDaysLeft: max(0, restDaysPerWeek - missedThisWeek));
}

/// Monday of [day]'s week (`DateTime.weekday` is 1 for Monday).
DateTime _weekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));

/// Local calendar day. Built from y/m/d (not by subtracting 24 h) so
/// daylight-saving changes never skip or repeat a day.
DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

DateTime _previousDay(DateTime day) =>
    DateTime(day.year, day.month, day.day - 1);
