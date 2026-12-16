import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/core/models/usage_summary.dart';
import 'package:tonica/core/progress/usage.dart';

void main() {
  const profile = Profile(
    instrument: Instrument.guitar,
    level: SkillLevel.beginner,
    createdAtMs: 0,
    reminderMinutes: 1140,
  );

  Attempt at(
    DateTime t, {
    bool isCorrect = true,
    bool isTrusted = false,
    String id = 'ear.note-catch',
    NoteSource? source = NoteSource.mic,
    int responseTimeMs = 800,
  }) => Attempt(
    exerciseId: id,
    kind: ExerciseKind.playNote,
    instrument: Instrument.guitar,
    isCorrect: isCorrect,
    isTrusted: isTrusted,
    responseTimeMs: responseTimeMs,
    createdAtMs: t.millisecondsSinceEpoch,
    source: source,
  );

  test('counts days from the first play and totals per exercise', () {
    final s = summarizeUsage(
      [
        at(DateTime(2026, 12, 1, 20), responseTimeMs: 500),
        at(DateTime(2026, 12, 1, 20, 1), isCorrect: false),
        at(DateTime(2026, 12, 2, 9), isTrusted: true, responseTimeMs: 1200),
        at(DateTime(2026, 12, 8, 9), id: 'ear.pitch-direction', source: null),
      ],
      profile,
      DateTime(2026, 12, 9, 12),
    );
    expect(s.activeDays, [0, 1, 7]);
    expect(s.daysSinceFirstPlay, 8);
    expect(s.hasReminder, isTrue);
    final catchUsage = s.exercises.firstWhere(
      (e) => e.exerciseId == 'ear.note-catch',
    );
    expect(catchUsage.answers, 3);
    expect(catchUsage.correct, 2);
    expect(catchUsage.trusted, 1);
    expect(catchUsage.micAnswers, 3);
    expect(catchUsage.medianResponseMs, 800);
  });

  test('nothing played yet: empty but valid', () {
    final s = summarizeUsage([], profile, DateTime(2026, 12, 9));
    expect(s.activeDays, isEmpty);
    expect(s.exercises, isEmpty);
  });

  test('the JSON round-trips and carries no names or dates', () {
    final s = summarizeUsage(
      [at(DateTime(2026, 12, 1, 20))],
      profile,
      DateTime(2026, 12, 3),
    );
    final json = s.toJson();
    expect(UsageSummary.fromJson(json).toJson(), json);
    expect(json.toString(), isNot(contains('2026')));
  });
}
