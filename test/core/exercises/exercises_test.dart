import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/exercises/evaluate_attempt.dart';
import 'package:tonica/core/exercises/generate_questions.dart';
import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/music/piano.dart';

const noteCatch = ExerciseDefinition(
  id: 'ear.note-catch',
  titleKey: 't',
  instructionsKey: 'i',
  instruments: [Instrument.guitar, Instrument.piano],
  questionCount: 20,
  params: PlayNoteParams(
    stimulus: Stimulus.sound,
    noteRanges: {
      Instrument.guitar: MidiRange(40, 64),
      Instrument.piano: MidiRange(60, 72),
    },
    isOctaveIgnored: true,
    toleranceCents: 40,
  ),
);

const pitchDirection = ExerciseDefinition(
  id: 'ear.pitch-direction',
  titleKey: 't',
  instructionsKey: 'i',
  instruments: [Instrument.guitar, Instrument.piano],
  questionCount: 30,
  params: ChooseAnswerParams(
    questionType: ChooseAnswerQuestionType.pitchDirection,
    range: MidiRange(55, 79),
    minIntervalSemitones: 2,
    maxIntervalSemitones: 7,
  ),
);

const chordQuality = ExerciseDefinition(
  id: 'ear.chord-quality',
  titleKey: 't',
  instructionsKey: 'i',
  instruments: [Instrument.guitar, Instrument.piano],
  questionCount: 20,
  lives: 3,
  params: ChooseAnswerParams(
    questionType: ChooseAnswerQuestionType.chordQuality,
    range: MidiRange(48, 60),
  ),
);

NoteEvent note(int midi, {double offsetCents = 0}) => NoteEvent(
  midi: midi,
  offsetCents: offsetCents,
  confidence: 1,
  source: NoteSource.touch,
  timestampMs: 0,
);

void main() {
  group('generateQuestions', () {
    test('same seed, same questions', () {
      List<int> targets(int seed) => [
        for (final q in generateQuestions(
          noteCatch,
          Instrument.piano,
          Random(seed),
        ))
          (q as PlayNoteQuestion).targetMidi,
      ];
      expect(targets(7), targets(7));
      expect(targets(7), isNot(targets(8)));
    });

    test('playNote targets stay in the instrument range, no repeats', () {
      final questions = generateQuestions(
        noteCatch,
        Instrument.guitar,
        Random(1),
      ).cast<PlayNoteQuestion>();
      expect(questions, hasLength(20));
      for (final q in questions) {
        expect(q.targetMidi, inInclusiveRange(40, 64));
      }
      for (var i = 1; i < questions.length; i++) {
        expect(questions[i].targetMidi, isNot(questions[i - 1].targetMidi));
      }
    });

    test('pitch direction pairs respect range, interval and answer', () {
      final questions = generateQuestions(
        pitchDirection,
        Instrument.piano,
        Random(3),
      ).cast<ChooseAnswerQuestion>();
      expect(questions, hasLength(30));
      for (final q in questions) {
        final [first, second] = q.stimulusMidis;
        expect(first, inInclusiveRange(55, 79));
        expect(second, inInclusiveRange(55, 79));
        expect((second - first).abs(), inInclusiveRange(2, 7));
        expect(q.correctOption, second > first ? 'up' : 'down');
        expect(q.options, ['up', 'down']);
      }
      final answers = questions.map((q) => q.correctOption).toSet();
      expect(answers, {'up', 'down'});
    });

    test('chord quality plays a major or minor triad on a new root', () {
      final questions = generateQuestions(
        chordQuality,
        Instrument.guitar,
        Random(3),
      ).cast<ChooseAnswerQuestion>();
      expect(questions, hasLength(20));
      int? previousRoot;
      for (final q in questions) {
        final [root, third, fifth] = q.stimulusMidis;
        expect(q.isStimulusChord, isTrue);
        expect(root, inInclusiveRange(48, 60));
        expect(root, isNot(previousRoot));
        expect(fifth - root, 7);
        expect(q.correctOption, third - root == 4 ? 'major' : 'minor');
        expect(q.options, ['major', 'minor']);
        previousRoot = root;
      }
      final answers = questions.map((q) => q.correctOption).toSet();
      expect(answers, {'major', 'minor'});
    });

    test('reading uses only white keys when asked', () {
      const reading = ExerciseDefinition(
        id: 'read.staff-sprint',
        titleKey: 't',
        instructionsKey: 'i',
        instruments: [Instrument.piano],
        questionCount: 40,
        params: PlayNoteParams(
          stimulus: Stimulus.staff,
          noteRanges: {Instrument.piano: MidiRange(60, 79)},
          isOctaveIgnored: false,
          toleranceCents: 0,
          isNaturalOnly: true,
        ),
      );
      final targets = generateQuestions(
        reading,
        Instrument.piano,
        Random(1),
      ).cast<PlayNoteQuestion>().map((q) => q.targetMidi);
      expect(targets.where(isBlackKey), isEmpty);
      expect(targets.toSet().length, greaterThan(8));
    });

    test('later-phase kinds are not generated yet', () {
      const chords = ExerciseDefinition(
        id: 'chords.basic',
        titleKey: 't',
        instructionsKey: 'i',
        instruments: [Instrument.guitar],
        questionCount: 1,
        params: PlayChordParams(chords: ['C']),
      );
      expect(
        () => generateQuestions(chords, Instrument.guitar, Random(1)),
        throwsUnsupportedError,
      );
    });
  });

  group('evaluateAttempt', () {
    const target = PlayNoteQuestion(57);

    test('playNote: right note, in tune', () {
      final result = evaluateAttempt(
        noteCatch,
        target,
        NoteResponse(note(57, offsetCents: 12)),
      );
      expect(result.isCorrect, isTrue);
      expect(result.expectedMidi, 57);
      expect(result.offsetCents, 12);
    });

    test('playNote: octave ignored when the exercise says so', () {
      expect(
        evaluateAttempt(noteCatch, target, NoteResponse(note(45))).isCorrect,
        isTrue,
      );
    });

    test('playNote: wrong note or too far out of tune', () {
      expect(
        evaluateAttempt(noteCatch, target, NoteResponse(note(58))).isCorrect,
        isFalse,
      );
      expect(
        evaluateAttempt(
          noteCatch,
          target,
          NoteResponse(note(57, offsetCents: -45)),
        ).isCorrect,
        isFalse,
      );
    });

    test('chooseAnswer compares the option', () {
      const question = ChooseAnswerQuestion(
        stimulusMidis: [60, 64],
        options: ['up', 'down'],
        correctOption: 'up',
      );
      final right = evaluateAttempt(
        pitchDirection,
        question,
        const OptionResponse('up'),
      );
      expect(right.isCorrect, isTrue);
      expect(right.chosenOption, 'up');
      expect(
        evaluateAttempt(
          pitchDirection,
          question,
          const OptionResponse('down'),
        ).isCorrect,
        isFalse,
      );
    });

    test('a mismatched response is a programming error', () {
      expect(
        () => evaluateAttempt(noteCatch, target, const OptionResponse('up')),
        throwsArgumentError,
      );
    });
  });
}
