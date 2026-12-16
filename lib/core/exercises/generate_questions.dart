import 'dart:math';

import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/music/chord.dart';
import 'package:tonica/core/music/interval.dart';
import 'package:tonica/core/music/piano.dart';

/// Builds the questions of one session. The same definition, instrument
/// and seeded [random] always give the same questions, so tests are
/// deterministic: pass `Random(42)` in tests and `Random()` in the app.
List<Question> generateQuestions(
  ExerciseDefinition definition,
  Instrument instrument,
  Random random,
) {
  return switch (definition.params) {
    final PlayNoteParams params => _playNoteQuestions(
      definition,
      params,
      instrument,
      random,
    ),
    final ChooseAnswerParams params => _chooseAnswerQuestions(
      definition,
      params,
      random,
    ),
    PlaySequenceParams() || PlayChordParams() => throw UnsupportedError(
      '${definition.kind.name} questions are not part of Phase 0',
    ),
  };
}

int _pickBetween(Random random, int low, int high) =>
    low + random.nextInt(high - low + 1);

List<Question> _playNoteQuestions(
  ExerciseDefinition definition,
  PlayNoteParams params,
  Instrument instrument,
  Random random,
) {
  final range = params.noteRanges[instrument];
  if (range == null) {
    throw ArgumentError('${definition.id} has no note range for $instrument');
  }
  final questions = <Question>[];
  int? previousMidi;
  while (questions.length < definition.questionCount) {
    final midi = _pickBetween(random, range.lowMidi, range.highMidi);
    if (params.isNaturalOnly && isBlackKey(midi)) continue;
    // Never the same note twice in a row, unless the range is one note.
    if (midi == previousMidi && range.lowMidi != range.highMidi) continue;
    questions.add(PlayNoteQuestion(midi));
    previousMidi = midi;
  }
  return questions;
}

List<Question> _chooseAnswerQuestions(
  ExerciseDefinition definition,
  ChooseAnswerParams params,
  Random random,
) => switch (params.questionType) {
  ChooseAnswerQuestionType.pitchDirection => _pitchDirectionQuestions(
    definition,
    params,
    random,
  ),
  ChooseAnswerQuestionType.chordQuality => _chordQualityQuestions(
    definition,
    params,
    random,
  ),
};

List<Question> _pitchDirectionQuestions(
  ExerciseDefinition definition,
  ChooseAnswerParams params,
  Random random,
) {
  final range = params.range;
  final questions = <Question>[];
  while (questions.length < definition.questionCount) {
    final first = _pickBetween(random, range.lowMidi, range.highMidi);
    final semitones = _pickBetween(
      random,
      params.minIntervalSemitones,
      params.maxIntervalSemitones,
    );
    final second = random.nextBool() ? first + semitones : first - semitones;
    if (!range.contains(second)) continue;
    questions.add(
      ChooseAnswerQuestion(
        stimulusMidis: [first, second],
        options: pitchDirectionOptions,
        correctOption: pitchDirectionOf(first, second).name,
      ),
    );
  }
  return questions;
}

List<Question> _chordQualityQuestions(
  ExerciseDefinition definition,
  ChooseAnswerParams params,
  Random random,
) {
  final range = params.range;
  final questions = <Question>[];
  int? previousRoot;
  while (questions.length < definition.questionCount) {
    final root = _pickBetween(random, range.lowMidi, range.highMidi);
    // A new root each time, so the ear compares colours, not pitches.
    if (root == previousRoot && range.lowMidi != range.highMidi) continue;
    final quality = random.nextBool() ? ChordQuality.major : ChordQuality.minor;
    questions.add(
      ChooseAnswerQuestion(
        stimulusMidis: triadMidis(root, quality),
        isStimulusChord: true,
        options: chordQualityOptions,
        correctOption: quality.name,
      ),
    );
    previousRoot = root;
  }
  return questions;
}
