import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/lesson.dart';

/// The answer to a lesson's question, saved like any other attempt
/// (RF-14). It counts as a `chooseAnswer` answer, so XP, streaks and
/// "Compartir mis datos" include lessons without a new table.
Attempt lessonAttempt(
  Lesson lesson, {
  required Instrument instrument,
  required String chosenOptionKey,
  required int responseTimeMs,
  required int nowMs,
}) => Attempt(
  exerciseId: lesson.id,
  kind: ExerciseKind.chooseAnswer,
  instrument: instrument,
  isCorrect: chosenOptionKey == lesson.question.correctOptionKey,
  responseTimeMs: responseTimeMs,
  createdAtMs: nowMs,
  correctOption: lesson.question.correctOptionKey,
  chosenOption: chosenOptionKey,
);

/// Ids of the lessons answered right at least once.
Set<String> completedLessonIds(Iterable<Attempt> attempts) => {
  for (final a in attempts)
    if (a.isCorrect && a.exerciseId.startsWith('lesson.')) a.exerciseId,
};
