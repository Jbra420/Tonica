import 'package:tonica/core/music/chord.dart';
import 'package:tonica/core/music/interval.dart';

/// One question of a session, generated from an exercise definition.
sealed class Question {
  const Question();
}

/// "Play this note."
final class PlayNoteQuestion extends Question {
  const PlayNoteQuestion(this.targetMidi);

  final int targetMidi;
}

/// "Listen and pick an answer." Options are shown with ARB keys.
final class ChooseAnswerQuestion extends Question {
  const ChooseAnswerQuestion({
    required this.stimulusMidis,
    required this.options,
    required this.correctOption,
    this.isStimulusChord = false,
  });

  /// Notes played as the stimulus: in order, or together when
  /// [isStimulusChord].
  final List<int> stimulusMidis;
  final bool isStimulusChord;
  final List<String> options;
  final String correctOption;
}

/// Option ids of a pitch-direction question.
final List<String> pitchDirectionOptions = [
  PitchDirection.up.name,
  PitchDirection.down.name,
];

/// Option ids of a chord-quality question.
final List<String> chordQualityOptions = [
  ChordQuality.major.name,
  ChordQuality.minor.name,
];
