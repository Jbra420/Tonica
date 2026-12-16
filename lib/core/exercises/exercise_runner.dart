import 'dart:async';
import 'dart:math';

import 'package:tonica/core/exercises/evaluate_attempt.dart';
import 'package:tonica/core/exercises/generate_questions.dart';
import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';

/// Where a session is.
enum ExercisePhase {
  /// The stimulus is playing; notes are ignored (the mic would hear it).
  presenting,

  /// Waiting for a note or an option.
  answering,

  /// Showing whether the last answer was right.
  feedback,

  /// All questions answered, or no lives left.
  finished,
}

/// A snapshot of the session for the screen to draw.
class ExerciseState {
  const ExerciseState({
    required this.phase,
    required this.questionIndex,
    required this.questionCount,
    required this.question,
    required this.correctCount,
    required this.streak,
    required this.bestStreak,
    this.livesLeft,
    this.lastAttempt,
  });

  final ExercisePhase phase;
  final int questionIndex;
  final int questionCount;
  final Question question;
  final int correctCount;

  /// Correct answers in a row right now, and the best of the session.
  final int streak;
  final int bestStreak;

  /// Null when the exercise has no lives.
  final int? livesLeft;
  final Attempt? lastAttempt;
}

/// Runs any exercise definition (RF-06, RF-07): presents each question,
/// listens to the note bus or to option taps, asks [evaluateAttempt] and
/// produces one [Attempt] per question.
///
/// It never knows where a note came from: mic, MIDI and touch all arrive
/// as `NoteEvent`s on the `notes` stream. The screen drives the timing:
/// it plays the stimulus, then calls [openAnswer]; it shows feedback,
/// then [next].
class ExerciseRunner {
  ExerciseRunner({
    required this.definition,
    required this.instrument,
    required Stream<NoteEvent> notes,
    Random? random,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
       questions = generateQuestions(
         definition,
         instrument,
         random ?? Random(),
       ) {
    _noteSubscription = notes.listen(_onNote);
    _state = ExerciseState(
      phase: ExercisePhase.presenting,
      questionIndex: 0,
      questionCount: questions.length,
      question: questions.first,
      correctCount: 0,
      streak: 0,
      bestStreak: 0,
      livesLeft: definition.lives,
    );
  }

  final ExerciseDefinition definition;
  final Instrument instrument;
  final List<Question> questions;
  final int Function() _nowMs;
  late final StreamSubscription<NoteEvent> _noteSubscription;
  final StreamController<ExerciseState> _states =
      StreamController<ExerciseState>.broadcast(sync: true);
  final StreamController<Attempt> _attempts =
      StreamController<Attempt>.broadcast(sync: true);
  late ExerciseState _state;
  int _answerOpenedAtMs = 0;

  /// The streak and lives before the last answer, to restore them if it
  /// is trusted.
  int _streakBeforeAnswer = 0;
  int? _livesBeforeAnswer;

  ExerciseState get state => _state;

  /// Every change of [state].
  Stream<ExerciseState> get states => _states.stream;

  /// One per answered question, to be saved (RF-08).
  Stream<Attempt> get attempts => _attempts.stream;

  /// The stimulus is over: from now on notes and options count.
  void openAnswer() {
    if (_state.phase != ExercisePhase.presenting) return;
    _answerOpenedAtMs = _nowMs();
    _emit(phase: ExercisePhase.answering);
  }

  /// An option was tapped (chooseAnswer).
  void chooseOption(String option) => _respond(OptionResponse(option), null);

  /// The hold of a "Duelo de afinación" round ended (RF-13): reached the
  /// target, or time ran out with the best hold so far.
  void reportHold({required int heldMs, int? midi, double? offsetCents}) =>
      _respond(
        HoldResponse(heldMs: heldMs, midi: midi, offsetCents: offsetCents),
        NoteSource.mic,
      );

  bool get _isHold => switch (definition.params) {
    PlayNoteParams(:final isHold) => isHold,
    _ => false,
  };

  /// Time ran out (e.g. the falling note landed): a wrong attempt.
  void timeOut() {
    if (_state.phase != ExercisePhase.answering) return;
    _record(const AttemptEvaluation(isCorrect: false), null, _expectedMidi());
  }

  /// "La toqué bien": the player says a missed note was right (the mic can
  /// fail with noise or a poor microphone). Only for a wrong `playNote`
  /// answer still on screen; emits the corrected attempt, which replaces
  /// the saved one.
  void trustLastAnswer() {
    final last = _state.lastAttempt;
    if (_state.phase != ExercisePhase.feedback ||
        definition.kind != ExerciseKind.playNote ||
        _isHold ||
        last == null ||
        last.isCorrect) {
      return;
    }
    final trusted = last.asTrusted();
    final streak = _streakBeforeAnswer + 1;
    _attempts.add(trusted);
    _emit(
      phase: ExercisePhase.feedback,
      correctCount: _state.correctCount + 1,
      streak: streak,
      bestStreak: max(streak, _state.bestStreak),
      livesLeft: _livesBeforeAnswer,
      lastAttempt: trusted,
    );
  }

  /// After feedback: next question, or the end.
  void next() {
    if (_state.phase != ExercisePhase.feedback) return;
    final nextIndex = _state.questionIndex + 1;
    if (nextIndex >= questions.length || _state.livesLeft == 0) {
      _emit(phase: ExercisePhase.finished);
      return;
    }
    _emit(
      phase: ExercisePhase.presenting,
      questionIndex: nextIndex,
      question: questions[nextIndex],
    );
  }

  void _onNote(NoteEvent note) {
    // A hold is measured from the mic readings, not from note onsets.
    if (definition.kind != ExerciseKind.playNote || _isHold) return;
    // A note that started before the question opened is a leftover (or
    // the stimulus itself heard by the mic).
    if (note.timestampMs < _answerOpenedAtMs) return;
    _respond(NoteResponse(note), note.source);
  }

  void _respond(AttemptResponse response, NoteSource? source) {
    if (_state.phase != ExercisePhase.answering) return;
    _record(
      evaluateAttempt(definition, _state.question, response),
      source,
      null,
    );
  }

  int? _expectedMidi() => switch (_state.question) {
    PlayNoteQuestion(:final targetMidi) => targetMidi,
    ChooseAnswerQuestion() => null,
  };

  void _record(AttemptEvaluation result, NoteSource? source, int? expected) {
    final nowMs = _nowMs();
    final correctOption = switch (_state.question) {
      ChooseAnswerQuestion(:final correctOption) => correctOption,
      PlayNoteQuestion() => null,
    };
    final attempt = Attempt(
      exerciseId: definition.id,
      kind: definition.kind,
      instrument: instrument,
      isCorrect: result.isCorrect,
      responseTimeMs: max(0, nowMs - _answerOpenedAtMs),
      createdAtMs: nowMs,
      source: source,
      expectedMidi: result.expectedMidi ?? expected,
      receivedMidi: result.receivedMidi,
      offsetCents: result.offsetCents,
      correctOption: result.correctOption ?? correctOption,
      chosenOption: result.chosenOption,
      holdMs: result.holdMs,
    );
    _streakBeforeAnswer = _state.streak;
    _livesBeforeAnswer = _state.livesLeft;
    final streak = result.isCorrect ? _state.streak + 1 : 0;
    final lives = _state.livesLeft;
    _attempts.add(attempt);
    _emit(
      phase: ExercisePhase.feedback,
      correctCount: _state.correctCount + (result.isCorrect ? 1 : 0),
      streak: streak,
      bestStreak: max(streak, _state.bestStreak),
      livesLeft: lives == null || result.isCorrect ? lives : lives - 1,
      lastAttempt: attempt,
    );
  }

  void _emit({
    required ExercisePhase phase,
    int? questionIndex,
    Question? question,
    int? correctCount,
    int? streak,
    int? bestStreak,
    int? livesLeft,
    Attempt? lastAttempt,
  }) {
    _state = ExerciseState(
      phase: phase,
      questionIndex: questionIndex ?? _state.questionIndex,
      questionCount: questions.length,
      question: question ?? _state.question,
      correctCount: correctCount ?? _state.correctCount,
      streak: streak ?? _state.streak,
      bestStreak: bestStreak ?? _state.bestStreak,
      livesLeft: livesLeft ?? _state.livesLeft,
      lastAttempt: phase == ExercisePhase.feedback
          ? lastAttempt
          : _state.lastAttempt,
    );
    _states.add(_state);
  }

  Future<void> dispose() async {
    await _noteSubscription.cancel();
    await _states.close();
    await _attempts.close();
  }
}
