import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/exercises/exercise_runner.dart';
import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/progress/session_score.dart';

import 'exercises_test.dart' show chordQuality, noteCatch, pitchDirection;

void main() {
  late StreamController<NoteEvent> notes;
  var nowMs = 1000;

  setUp(() {
    notes = StreamController<NoteEvent>.broadcast(sync: true);
    nowMs = 1000;
  });
  tearDown(() => notes.close());

  ExerciseRunner runnerFor(ExerciseDefinition definition) => ExerciseRunner(
    definition: definition,
    instrument: Instrument.piano,
    notes: notes.stream,
    random: Random(5),
    nowMs: () => nowMs,
  );

  NoteEvent note(int midi, NoteSource source, {int? atMs}) => NoteEvent(
    midi: midi,
    offsetCents: 0,
    confidence: 1,
    source: source,
    timestampMs: atMs ?? nowMs,
  );

  int target(ExerciseRunner r) =>
      (r.state.question as PlayNoteQuestion).targetMidi;

  test('playNote: same result from mic, MIDI and touch', () {
    for (final source in NoteSource.values) {
      final runner = runnerFor(noteCatch);
      final attempts = <Attempt>[];
      runner.attempts.listen(attempts.add);
      runner.openAnswer();
      nowMs += 800;
      notes.add(note(target(runner), source));
      expect(attempts.single.isCorrect, isTrue, reason: source.name);
      expect(attempts.single.source, source);
      expect(attempts.single.responseTimeMs, 800);
      expect(runner.state.phase, ExercisePhase.feedback);
      expect(runner.state.streak, 1);
    }
  });

  test('notes are ignored while the stimulus plays or after answering', () {
    final runner = runnerFor(noteCatch);
    final attempts = <Attempt>[];
    runner.attempts.listen(attempts.add);
    notes.add(note(target(runner), NoteSource.mic)); // presenting
    expect(attempts, isEmpty);
    runner.openAnswer();
    // Started before the question opened: a leftover.
    notes.add(note(target(runner), NoteSource.mic, atMs: nowMs - 50));
    expect(attempts, isEmpty);
    notes
      ..add(note(target(runner) + 1, NoteSource.touch))
      ..add(note(target(runner), NoteSource.touch)); // already answered
    expect(attempts.single.isCorrect, isFalse);
    expect(runner.state.streak, 0);
  });

  test('a full session ends with counts and streaks', () {
    final runner = runnerFor(noteCatch);
    final phases = <ExercisePhase>[];
    runner.states.listen((s) => phases.add(s.phase));
    for (var i = 0; i < noteCatch.questionCount; i++) {
      runner.openAnswer();
      final right = target(runner);
      notes.add(note(i == 3 ? right + 2 : right, NoteSource.midi));
      runner.next();
    }
    expect(runner.state.phase, ExercisePhase.finished);
    expect(runner.state.correctCount, noteCatch.questionCount - 1);
    expect(runner.state.bestStreak, noteCatch.questionCount - 4);
    expect(phases.last, ExercisePhase.finished);
  });

  test('timeOut records a wrong attempt with the expected note', () {
    final runner = runnerFor(noteCatch);
    final attempts = <Attempt>[];
    runner.attempts.listen(attempts.add);
    final expected = target(runner);
    runner
      ..timeOut() // ignored: not answering yet
      ..openAnswer()
      ..timeOut();
    expect(attempts.single.isCorrect, isFalse);
    expect(attempts.single.expectedMidi, expected);
    expect(attempts.single.receivedMidi, isNull);
  });

  test('"La toqué bien" turns a missed note into a trusted right one', () {
    final runner = runnerFor(noteCatch);
    final attempts = <Attempt>[];
    runner.attempts.listen(attempts.add);
    // First a right answer, so there is a streak to restore.
    runner.openAnswer();
    notes.add(note(target(runner), NoteSource.mic));
    runner
      ..next()
      ..openAnswer();
    notes.add(note(target(runner) + 1, NoteSource.mic));
    expect(runner.state.streak, 0);

    runner.trustLastAnswer();
    expect(attempts, hasLength(3));
    final trusted = attempts.last;
    expect(trusted.isCorrect, isTrue);
    expect(trusted.isTrusted, isTrue);
    expect(trusted.createdAtMs, attempts[1].createdAtMs);
    expect(runner.state.correctCount, 2);
    expect(runner.state.streak, 2);
    // Only once, and never for a right answer.
    runner.trustLastAnswer();
    expect(attempts, hasLength(3));
  });

  test('"La toqué bien" does nothing in chooseAnswer games', () {
    final runner = runnerFor(pitchDirection);
    final attempts = <Attempt>[];
    runner.attempts.listen(attempts.add);
    runner
      ..openAnswer()
      ..chooseOption('nope')
      ..trustLastAnswer();
    expect(attempts.single.isCorrect, isFalse);
  });

  test('chooseAnswer uses options and ignores notes', () {
    final runner = runnerFor(pitchDirection);
    final attempts = <Attempt>[];
    runner.attempts.listen(attempts.add);
    final question = runner.state.question as ChooseAnswerQuestion;
    runner.openAnswer();
    notes.add(note(60, NoteSource.touch));
    expect(attempts, isEmpty);
    runner.chooseOption(question.correctOption);
    expect(attempts.single.isCorrect, isTrue);
    expect(attempts.single.chosenOption, question.correctOption);
    expect(attempts.single.kind, ExerciseKind.chooseAnswer);
  });

  test('stars and XP are computed', () {
    expect(starsFor(correct: 8, total: 8), 3);
    expect(starsFor(correct: 6, total: 8), 2);
    expect(starsFor(correct: 4, total: 10), 1);
    expect(starsFor(correct: 1, total: 10), 0);
    expect(starsFor(correct: 0, total: 0), 0);
    expect(xpForAnswer(isCorrect: false, streak: 0), 0);
    expect(xpForAnswer(isCorrect: true, streak: 1), 10);
    expect(xpForAnswer(isCorrect: true, streak: 4), 16);
    expect(xpForAnswer(isCorrect: true, streak: 30), 20);
  });

  test('falling notes land sooner at higher levels', () {
    final times = [for (final l in SkillLevel.values) answerTimeMsFor(l)];
    expect(
      times,
      orderedEquals(<int>[...times]..sort((a, b) => b.compareTo(a))),
    );
    expect(times.first, greaterThanOrEqualTo(6000));
  });

  group('lives', () {
    String wrongOption(ExerciseRunner r) {
      final q = r.state.question as ChooseAnswerQuestion;
      return q.options.firstWhere((o) => o != q.correctOption);
    }

    test('each wrong answer costs a life; the last one ends the game', () {
      final runner = runnerFor(chordQuality);
      expect(runner.state.livesLeft, 3);
      runner
        ..openAnswer()
        ..chooseOption(
          (runner.state.question as ChooseAnswerQuestion).correctOption,
        );
      expect(runner.state.livesLeft, 3);
      for (var lost = 1; lost <= 3; lost++) {
        runner
          ..next()
          ..openAnswer()
          ..chooseOption(wrongOption(runner));
        expect(runner.state.livesLeft, 3 - lost);
      }
      runner.next();
      expect(runner.state.phase, ExercisePhase.finished);
      expect(runner.state.questionIndex, 3);
      expect(runner.state.correctCount, 1);
    });

    test('a trusted answer gives the life back', () {
      const withLives = ExerciseDefinition(
        id: 'ear.note-catch',
        titleKey: 't',
        instructionsKey: 'i',
        instruments: [Instrument.piano],
        questionCount: 5,
        lives: 1,
        params: PlayNoteParams(
          stimulus: Stimulus.sound,
          noteRanges: {Instrument.piano: MidiRange(60, 72)},
          isOctaveIgnored: false,
          toleranceCents: 40,
        ),
      );
      final runner = runnerFor(withLives)..openAnswer();
      notes.add(note(target(runner) + 1, NoteSource.mic));
      expect(runner.state.livesLeft, 0);
      runner.trustLastAnswer();
      expect(runner.state.livesLeft, 1);
      runner.next();
      expect(runner.state.phase, ExercisePhase.presenting);
    });

    test('without lives the game runs to the end', () {
      final runner = runnerFor(pitchDirection);
      expect(runner.state.livesLeft, isNull);
    });
  });

  group('hold duel (RF-13)', () {
    const duel = ExerciseDefinition(
      id: 'tune.hold-duel',
      titleKey: 't',
      instructionsKey: 'i',
      instruments: [Instrument.piano],
      questionCount: 3,
      params: PlayNoteParams(
        stimulus: Stimulus.soundAndVisual,
        noteRanges: {Instrument.piano: MidiRange(60, 72)},
        isOctaveIgnored: true,
        toleranceCents: 10,
        holdMs: 3000,
      ),
    );

    test('notes on the bus are ignored; the hold decides', () {
      final runner = runnerFor(duel);
      final attempts = <Attempt>[];
      runner.attempts.listen(attempts.add);
      runner.openAnswer();
      notes.add(note(target(runner), NoteSource.mic));
      expect(attempts, isEmpty);
      runner.reportHold(heldMs: 3100, midi: target(runner), offsetCents: 4);
      expect(attempts.single.isCorrect, isTrue);
      expect(attempts.single.holdMs, 3100);
      expect(attempts.single.source, NoteSource.mic);
    });

    test('a short hold is wrong and cannot be trusted', () {
      final runner = runnerFor(duel);
      final attempts = <Attempt>[];
      runner.attempts.listen(attempts.add);
      runner
        ..openAnswer()
        ..reportHold(heldMs: 1200)
        ..trustLastAnswer();
      expect(attempts.single.isCorrect, isFalse);
      expect(attempts.single.holdMs, 1200);
      expect(runner.state.correctCount, 0);
    });
  });
}
