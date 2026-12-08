import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';

/// The parts of the 5-minute daily session (RF-09), in order.
enum SessionBlock { tune, ear, technique }

/// One step of the daily session: tuning (no exercise) or a short game.
class SessionStep {
  const SessionStep.tune() : block = SessionBlock.tune, exercise = null;

  const SessionStep.play(this.block, ExerciseDefinition this.exercise);

  final SessionBlock block;

  /// Already shortened to fit the session; null for [SessionBlock.tune].
  final ExerciseDefinition? exercise;
}

/// Questions per game inside the session: about 1–2 minutes each.
const sessionQuestionCount = 6;

/// How many recent answers per exercise decide which one needs practice.
const _recentAnswers = 20;

/// Picks today's steps: tune (guitar only) → an ear game → a technique
/// game. In each block the game that costs the most wins: the one never
/// played, else the lowest recent accuracy, else the one played longest
/// ago. Pure and deterministic, so the same history gives the same plan.
///
/// A block is skipped when no exercise fits it. `chooseAnswer` games
/// train the ear; games where you play notes train technique.
List<SessionStep> planDailySession({
  required Instrument instrument,
  required List<ExerciseDefinition> exercises,
  required List<Attempt> attempts,
}) {
  final available = [
    for (final e in exercises)
      if (e.instruments.contains(instrument)) e,
  ];
  final stats = _statsById(attempts.where((a) => a.instrument == instrument));

  SessionStep? pick(SessionBlock block) {
    final candidates = [
      for (final e in available)
        if (_blockOf(e.kind) == block) e,
    ];
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => _compareNeed(stats[a.id], stats[b.id]));
    final chosen = candidates.first;
    return SessionStep.play(
      block,
      chosen.withQuestionCount(
        chosen.questionCount < sessionQuestionCount
            ? chosen.questionCount
            : sessionQuestionCount,
      ),
    );
  }

  // `?expr` inside a list literal adds the element only when not null.
  return [
    if (instrument == Instrument.guitar) const SessionStep.tune(),
    ?pick(SessionBlock.ear),
    ?pick(SessionBlock.technique),
  ];
}

SessionBlock _blockOf(ExerciseKind kind) => switch (kind) {
  ExerciseKind.chooseAnswer => SessionBlock.ear,
  ExerciseKind.playNote ||
  ExerciseKind.playSequence ||
  ExerciseKind.playChord => SessionBlock.technique,
};

class _Stats {
  int answers = 0;
  int correct = 0;
  int lastPlayedMs = 0;

  double get accuracy => correct / answers;
}

/// Accuracy over the last [_recentAnswers] answers of each exercise.
Map<String, _Stats> _statsById(Iterable<Attempt> attempts) {
  final newestFirst = attempts.toList()
    ..sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
  final byId = <String, _Stats>{};
  for (final a in newestFirst) {
    final stats = byId.putIfAbsent(
      a.exerciseId,
      () => _Stats()..lastPlayedMs = a.createdAtMs,
    );
    if (stats.answers == _recentAnswers) continue;
    stats.answers++;
    if (a.isCorrect) stats.correct++;
  }
  return byId;
}

/// Negative when [a] needs practice more than [b]. Never played first.
int _compareNeed(_Stats? a, _Stats? b) {
  if (a == null || b == null) {
    return (a == null ? 0 : 1) - (b == null ? 0 : 1);
  }
  final byAccuracy = a.accuracy.compareTo(b.accuracy);
  if (byAccuracy != 0) return byAccuracy;
  return a.lastPlayedMs.compareTo(b.lastPlayedMs);
}
