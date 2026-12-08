import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/core/models/usage_summary.dart';
import 'package:tonica/core/progress/progress_summary.dart';

/// Builds the anonymous summary for "Compartir mis datos" from the saved
/// attempts (oldest first) and the profile.
UsageSummary summarizeUsage(
  List<Attempt> attempts,
  Profile profile,
  DateTime now,
) {
  final days = <DateTime>{
    for (final a in attempts)
      _day(DateTime.fromMillisecondsSinceEpoch(a.createdAtMs)),
  }.toList()..sort();
  final firstDay = days.isEmpty ? _day(now) : days.first;

  final byExercise = <String, List<Attempt>>{};
  for (final a in attempts) {
    (byExercise[a.exerciseId] ??= []).add(a);
  }

  return UsageSummary(
    instrument: profile.instrument,
    level: profile.level,
    activeDays: [for (final d in days) _daysBetween(firstDay, d)],
    daysSinceFirstPlay: _daysBetween(firstDay, _day(now)),
    dayStreak: summarizeProgress(attempts, now).dayStreak,
    hasReminder: profile.reminderMinutes != null,
    exercises: [
      for (final MapEntry(key: id, value: list) in byExercise.entries)
        ExerciseUsage(
          exerciseId: id,
          answers: list.length,
          correct: list.where((a) => a.isCorrect).length,
          trusted: list.where((a) => a.isTrusted).length,
          micAnswers: list.where((a) => a.source == NoteSource.mic).length,
          medianResponseMs: _median([for (final a in list) a.responseTimeMs]),
        ),
    ]..sort((a, b) => a.exerciseId.compareTo(b.exerciseId)),
  );
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// Whole calendar days; rounding absorbs a daylight-saving hour.
int _daysBetween(DateTime from, DateTime to) =>
    (to.difference(from).inHours / 24).round();

int _median(List<int> values) {
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}
