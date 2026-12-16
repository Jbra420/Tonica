import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/music/pitch.dart';

/// What the learner did: played a note, or tapped an option.
sealed class AttemptResponse {
  const AttemptResponse();
}

final class NoteResponse extends AttemptResponse {
  const NoteResponse(this.note);

  final NoteEvent note;
}

final class OptionResponse extends AttemptResponse {
  const OptionResponse(this.option);

  final String option;
}

/// How long the note was held in tune (RF-13), and the last pitch heard.
final class HoldResponse extends AttemptResponse {
  const HoldResponse({required this.heldMs, this.midi, this.offsetCents});

  final int heldMs;
  final int? midi;
  final double? offsetCents;
}

/// The verdict on one response, plus the details worth saving.
class AttemptEvaluation {
  const AttemptEvaluation({
    required this.isCorrect,
    this.expectedMidi,
    this.receivedMidi,
    this.offsetCents,
    this.correctOption,
    this.chosenOption,
    this.holdMs,
  });

  final bool isCorrect;
  final int? expectedMidi;
  final int? receivedMidi;
  final double? offsetCents;
  final String? correctOption;
  final String? chosenOption;
  final int? holdMs;
}

/// Pure decision: is [response] a correct answer to [question]?
AttemptEvaluation evaluateAttempt(
  ExerciseDefinition definition,
  Question question,
  AttemptResponse response,
) {
  return switch ((definition.params, question, response)) {
    (
      final PlayNoteParams params,
      PlayNoteQuestion(:final targetMidi),
      NoteResponse(:final note),
    ) =>
      AttemptEvaluation(
        isCorrect:
            (params.isOctaveIgnored
                ? isSamePitchClass(note.midi, targetMidi)
                : note.midi == targetMidi) &&
            note.offsetCents.abs() <= params.toleranceCents,
        expectedMidi: targetMidi,
        receivedMidi: note.midi,
        offsetCents: note.offsetCents,
      ),
    (
      PlayNoteParams(holdMs: final target?),
      PlayNoteQuestion(:final targetMidi),
      HoldResponse(:final heldMs, :final midi, :final offsetCents),
    ) =>
      AttemptEvaluation(
        isCorrect: heldMs >= target,
        expectedMidi: targetMidi,
        receivedMidi: midi,
        offsetCents: offsetCents,
        holdMs: heldMs,
      ),
    (
      ChooseAnswerParams(),
      ChooseAnswerQuestion(:final correctOption),
      OptionResponse(:final option),
    ) =>
      AttemptEvaluation(
        isCorrect: option == correctOption,
        correctOption: correctOption,
        chosenOption: option,
      ),
    _ => throw ArgumentError(
      'Cannot evaluate ${response.runtimeType} to ${question.runtimeType} '
      'for a ${definition.kind.name} exercise',
    ),
  };
}
