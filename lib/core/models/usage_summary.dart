import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/json_reader.dart';

/// What "Compartir mis datos" sends (Phase 1 retention, no analytics):
/// counts only. No names, no dates, no audio, no device ids. Days are
/// counted from the first day played, so retention (day 2, day 7) can be
/// computed without knowing when that was.
///
/// `tools/usage_report.py` reads these files; this class defines the
/// format.
class UsageSummary {
  const UsageSummary({
    required this.instrument,
    required this.level,
    required this.activeDays,
    required this.daysSinceFirstPlay,
    required this.dayStreak,
    required this.hasReminder,
    required this.exercises,
  });

  factory UsageSummary.fromJson(Object? json) {
    final r = JsonReader(json, 'usage');
    final format = r.string('format');
    if (format != formatName) {
      throw FormatException('usage.format: expected $formatName: $format');
    }
    return UsageSummary(
      instrument: r.enumValue('instrument', Instrument.values),
      level: r.enumValue('level', SkillLevel.values),
      activeDays: r.list('activeDays', (item, path) {
        if (item is int && item >= 0) return item;
        throw FormatException('$path: expected a day number ≥ 0');
      }),
      daysSinceFirstPlay: r.integer('daysSinceFirstPlay'),
      dayStreak: r.integer('dayStreak'),
      hasReminder: r.boolean('hasReminder'),
      exercises: r.list(
        'exercises',
        (item, path) => ExerciseUsage.fromJson(JsonReader(item, path)),
      ),
    );
  }

  static const formatName = 'tonica-usage-1';

  final Instrument instrument;
  final SkillLevel level;

  /// Days with practice, counted from the first one (day 0), ascending.
  final List<int> activeDays;

  /// Days from the first play to the moment of sharing.
  final int daysSinceFirstPlay;
  final int dayStreak;
  final bool hasReminder;
  final List<ExerciseUsage> exercises;

  Map<String, Object?> toJson() => {
    'format': formatName,
    'instrument': instrument.name,
    'level': level.name,
    'activeDays': activeDays,
    'daysSinceFirstPlay': daysSinceFirstPlay,
    'dayStreak': dayStreak,
    'hasReminder': hasReminder,
    'exercises': [for (final e in exercises) e.toJson()],
  };
}

/// Totals for one exercise.
class ExerciseUsage {
  const ExerciseUsage({
    required this.exerciseId,
    required this.answers,
    required this.correct,
    required this.trusted,
    required this.micAnswers,
    required this.medianResponseMs,
  });

  factory ExerciseUsage.fromJson(JsonReader r) => ExerciseUsage(
    exerciseId: r.string('exerciseId'),
    answers: r.integer('answers'),
    correct: r.integer('correct'),
    trusted: r.integer('trusted'),
    micAnswers: r.integer('micAnswers'),
    medianResponseMs: r.integer('medianResponseMs'),
  );

  final String exerciseId;
  final int answers;

  /// Includes the [trusted] ones ("La toqué bien").
  final int correct;
  final int trusted;
  final int micAnswers;
  final int medianResponseMs;

  Map<String, Object?> toJson() => {
    'exerciseId': exerciseId,
    'answers': answers,
    'correct': correct,
    'trusted': trusted,
    'micAnswers': micAnswers,
    'medianResponseMs': medianResponseMs,
  };
}
