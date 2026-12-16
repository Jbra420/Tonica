import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/exercises/exercise_runner.dart';
import 'package:tonica/core/exercises/hold_tracker.dart';
import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/music/guitar_tuning.dart';
import 'package:tonica/core/music/pitch.dart';
import 'package:tonica/core/progress/session_score.dart';
import 'package:tonica/features/exercise/falling_note.dart';
import 'package:tonica/features/exercise/hold_ring.dart';
import 'package:tonica/instruments/fretboard/fretboard_view.dart';
import 'package:tonica/instruments/piano_keyboard/piano_keyboard_view.dart';
import 'package:tonica/instruments/staff/staff_view.dart';
import 'package:tonica/instruments/touch_input.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/platform/midi_input.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/game_stage/game_stage.dart';
import 'package:tonica/ui/game_stage/session_results.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/l10n_lookup.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/mic_setup_panel.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// One play-through of an exercise (RF-06, RF-07). The [ExerciseRunner]
/// decides what is right; this widget only does the timing (stimulus,
/// falling note, pause after feedback) and draws.
///
/// Inputs depend on the instrument, never on the exercise: guitar is
/// heard through the mic, piano is touched on screen or played on a MIDI
/// keyboard. All of them reach the runner through the note bus.
class ExerciseSession extends StatefulWidget {
  const ExerciseSession({
    required this.definition,
    required this.instrument,
    required this.level,
    required this.onExit,
    this.onRepeat,
    this.onNext,
    this.onAttempt,
    super.key,
  });

  final ExerciseDefinition definition;
  final Instrument instrument;
  final SkillLevel level;
  final VoidCallback onExit;

  /// One of these shows on the results: "Otra vez" or, inside the daily
  /// session, "Siguiente".
  final VoidCallback? onRepeat;
  final VoidCallback? onNext;

  /// Each answered question, to be saved (RF-08).
  final ValueChanged<Attempt>? onAttempt;

  @override
  State<ExerciseSession> createState() => _ExerciseSessionState();
}

class _ExerciseSessionState extends State<ExerciseSession>
    with SingleTickerProviderStateMixin {
  late final NoteBus _bus = Inject.of<NoteBus>(context);
  late final MicInput _mic = Inject.of<MicInput>(context);
  late final Synth _synth = Inject.of<Synth>(context);
  late final TouchInput _touch = TouchInput(_bus);
  late final ExerciseRunner _runner;
  final List<StreamSubscription<Object>> _subscriptions = [];
  final GameFeedbackController _feedback = GameFeedbackController();
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: answerTimeMsFor(widget.level)),
  )..addStatusListener(_onFallStatus);
  late final List<bool?> _results = List.filled(
    widget.definition.questionCount,
    null,
  );
  Timer? _timer;
  bool _hasStarted = false;
  bool _isUsingMic = false;
  MicSetupStep? _micStep;
  int _xp = 0;

  bool get _isPlayNote => widget.definition.kind == ExerciseKind.playNote;

  /// "Duelo de afinación" (RF-13): hold the note instead of hitting it.
  int? get _holdMs => switch (widget.definition.params) {
    PlayNoteParams(:final holdMs) => holdMs,
    _ => null,
  };

  MidiRange? get _pianoRange => switch (widget.definition.params) {
    PlayNoteParams(:final noteRanges) => noteRanges[Instrument.piano],
    _ => null,
  };

  HoldTracker? _hold;
  int _bestHoldMs = 0;

  /// Guitar notes come from the mic; a piano player taps or uses MIDI.
  bool get _needsMic => _isPlayNote && widget.instrument == Instrument.guitar;

  ToneTimbre get _timbre => widget.instrument == Instrument.guitar
      ? ToneTimbre.guitar
      : ToneTimbre.piano;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `Inject.of` can't run in initState; this runs right after it.
    if (_hasStarted) return;
    _hasStarted = true;
    _runner = ExerciseRunner(
      definition: widget.definition,
      instrument: widget.instrument,
      notes: _bus.events,
    );
    _subscriptions
      ..add(_runner.states.listen(_onState))
      ..add(_runner.attempts.listen((a) => widget.onAttempt?.call(a)));
    if (_isPlayNote && widget.instrument == Instrument.piano) {
      unawaited(Inject.of<MidiInput>(context).start());
    }
    if (!_needsMic) {
      _present();
    } else if (_mic.isCalibrated) {
      unawaited(_startMic());
    } else {
      _micStep = MicSetupStep.intro;
    }
  }

  Future<void> _enableMic() async {
    if (!await _mic.requestPermission()) {
      setState(() => _micStep = MicSetupStep.denied);
      return;
    }
    setState(() => _micStep = MicSetupStep.calibrating);
    await _mic.calibrate();
    if (mounted) await _startMic();
  }

  Future<void> _startMic() async {
    _isUsingMic = true;
    await _mic.start();
    if (!mounted) return;
    final status = _mic.status.value;
    setState(() {
      _micStep = switch (status) {
        MicStatus.denied => MicSetupStep.denied,
        MicStatus.failed => MicSetupStep.failed,
        _ => null,
      };
    });
    if (_micStep == null) _present();
  }

  /// Plays the stimulus, then opens the answer. With the mic on, it waits
  /// for the tone to fade so the mic doesn't take it for the answer.
  void _present() {
    final state = _runner.state;
    unawaited(
      _playStimulus(state.question).then((_) {
        _timer?.cancel();
        _timer = Timer(Duration(milliseconds: _isUsingMic ? 1100 : 450), () {
          if (mounted && _runner.state.questionIndex == state.questionIndex) {
            _runner.openAnswer();
          }
        });
      }),
    );
  }

  Future<void> _playStimulus(Question question, {bool isReplay = false}) =>
      switch (question) {
        PlayNoteQuestion(:final targetMidi) => _synth.playSequence(
          _hasSound || isReplay ? [targetMidi] : const [],
          timbre: _timbre,
        ),
        ChooseAnswerQuestion(:final stimulusMidis, isStimulusChord: true) =>
          _synth.playChord(stimulusMidis, timbre: _timbre),
        ChooseAnswerQuestion(:final stimulusMidis) => _synth.playSequence(
          stimulusMidis,
          timbre: _timbre,
        ),
      };

  bool get _hasSound => switch (widget.definition.params) {
    PlayNoteParams(:final stimulus) =>
      stimulus == Stimulus.sound || stimulus == Stimulus.soundAndVisual,
    _ => true,
  };

  void _replay() =>
      unawaited(_playStimulus(_runner.state.question, isReplay: true));

  void _onState(ExerciseState state) {
    switch (state.phase) {
      case ExercisePhase.presenting:
        _present();
      case ExercisePhase.answering:
        if (_holdMs != null) {
          _startHold(state);
        } else if (_isPlayNote) {
          _fall.forward(from: 0).ignore();
        }
      case ExercisePhase.feedback:
        _fall.stop();
        _stopHold();
        _showFeedback(state);
      case ExercisePhase.finished:
        break;
    }
    setState(() {});
  }

  void _showFeedback(ExerciseState state) {
    final attempt = state.lastAttempt!;
    _results[state.questionIndex] = attempt.isCorrect;
    if (attempt.isCorrect) {
      final xp = xpForAnswer(isCorrect: true, streak: state.streak);
      _xp += xp;
      final midi = attempt.expectedMidi ?? attempt.receivedMidi;
      _feedback.correct(xp: xp, colors: [if (midi != null) noteColor(midi)]);
    } else {
      _feedback.wrong();
      // Let them hear what it should have been.
      if (attempt.expectedMidi case final midi?) {
        _synth.play(midi, timbre: _timbre);
      }
    }
    _timer?.cancel();
    _timer = Timer(
      Duration(
        milliseconds: attempt.isCorrect
            ? 1100
            // A little longer with the mic, to leave time for "La toqué bien".
            : (_isUsingMic ? 3000 : 2000),
      ),
      _runner.next,
    );
  }

  void _startHold(ExerciseState state) {
    final params = widget.definition.params as PlayNoteParams;
    final target = (state.question as PlayNoteQuestion).targetMidi;
    _hold = HoldTracker(
      targetMidi: target,
      toleranceCents: holdToleranceCentsFor(
        widget.level,
        params.toleranceCents,
      ),
      isOctaveIgnored: params.isOctaveIgnored,
    );
    _mic.reading.addListener(_onHoldReading);
    // Time to find the note, then the hold itself.
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: params.holdMs! + 7000), () {
      final hold = _hold;
      if (hold != null) _reportHold(hold.bestMs);
    });
  }

  void _onHoldReading() {
    final hold = _hold;
    final reading = _mic.reading.value;
    if (hold == null || reading == null) return;
    final note = reading.note;
    hold.add(
      timestampMs: reading.timestampMs,
      midi: note?.midi,
      offsetCents: note?.offsetCents,
    );
    if (hold.heldMs >= _holdMs!) {
      _reportHold(hold.heldMs);
    } else {
      setState(() {});
    }
  }

  void _reportHold(int heldMs) {
    final note = _mic.reading.value?.note;
    _bestHoldMs = max(_bestHoldMs, heldMs);
    _stopHold();
    _runner.reportHold(
      heldMs: heldMs,
      midi: note?.midi,
      offsetCents: note?.offsetCents,
    );
  }

  void _stopHold() {
    if (_hold == null) return;
    _mic.reading.removeListener(_onHoldReading);
    _hold = null;
  }

  void _onFallStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _runner.timeOut();
  }

  void _onKey(int midi) {
    _synth.play(midi, timbre: ToneTimbre.piano);
    _touch.press(midi);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopHold();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(_runner.dispose());
    if (_isUsingMic) unawaited(_mic.stop());
    _fall.dispose();
    _feedback.dispose();
    super.dispose();
  }

  MascotMood get _mood {
    final state = _runner.state;
    return switch (state.phase) {
      ExercisePhase.presenting => MascotMood.listening,
      ExercisePhase.answering => MascotMood.thinking,
      ExercisePhase.feedback =>
        state.lastAttempt!.isCorrect
            ? (state.streak >= 3 ? MascotMood.celebrate : MascotMood.happy)
            : MascotMood.sad,
      ExercisePhase.finished => MascotMood.celebrate,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = textForKey(
      l10n,
      widget.definition.titleKeyFor(widget.instrument),
    );
    if (_micStep case final step?) {
      return TonicaScaffold(
        title: title,
        body: Center(
          child: SingleChildScrollView(
            child: MicSetupPanel(step: step, onEnable: _enableMic),
          ),
        ),
      );
    }
    final state = _runner.state;
    if (state.phase == ExercisePhase.finished) {
      return SessionResults(
        stars: starsFor(
          correct: state.correctCount,
          total: state.questionCount,
        ),
        correct: state.correctCount,
        total: state.questionCount,
        xp: _xp,
        bestStreak: state.bestStreak,
        isOutOfLives: state.livesLeft == 0,
        onRepeat: widget.onRepeat,
        onNext: widget.onNext,
        onExit: widget.onExit,
      );
    }
    return GameStage(
      results: _results,
      questionIndex: state.questionIndex,
      streak: state.streak,
      lives: switch ((state.livesLeft, widget.definition.lives)) {
        (final left?, final total?) => (left: left, total: total),
        _ => null,
      },
      mood: _mood,
      feedback: _feedback,
      onClose: widget.onExit,
      prompt: switch (state.question) {
        final PlayNoteQuestion q when _holdMs != null => _holdPrompt(
          l10n,
          state,
          q,
        ),
        final PlayNoteQuestion q => _playNotePrompt(l10n, state, q),
        final ChooseAnswerQuestion q => _chooseAnswerPrompt(l10n, state, q),
      },
      instrument: switch (state.question) {
        final PlayNoteQuestion q => _instrument(state, q),
        ChooseAnswerQuestion() => null,
      },
    );
  }

  Widget _playNotePrompt(
    AppLocalizations l10n,
    ExerciseState state,
    PlayNoteQuestion question,
  ) {
    final params = widget.definition.params as PlayNoteParams;
    final target = question.targetMidi;
    final label = params.stimulus == Stimulus.sound
        ? '?'
        : params.isOctaveIgnored
        ? pitchClassName(target)
        : noteName(target);
    final attempt = state.phase == ExercisePhase.feedback
        ? state.lastAttempt
        : null;
    final text = Theme.of(context).textTheme;
    final hint = switch (state.phase) {
      ExercisePhase.presenting when !_hasSound => l10n.exerciseGetReady,
      ExercisePhase.presenting => l10n.exerciseListen,
      ExercisePhase.answering when params.stimulus == Stimulus.staff =>
        l10n.exerciseStaffPlayIt,
      ExercisePhase.answering => l10n.exercisePlayIt,
      _ when attempt == null || attempt.isCorrect => ' ',
      _ when attempt.receivedMidi == null => l10n.exerciseTimeUp,
      _ => l10n.exerciseAnswerWas(label),
    };
    return Column(
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: params.stimulus == Stimulus.staff
                ? _staff(state, target)
                : FallingNote(
                    // A new key per question restarts the pop-in animation.
                    key: ValueKey(state.questionIndex),
                    fall: _fall,
                    label: label,
                    color: noteColor(target),
                    isVisible: state.phase != ExercisePhase.feedback,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(hint, style: text.titleLarge, textAlign: TextAlign.center),
        // The mic can miss a well-played note (noise, a poor microphone):
        // the player may say so ("confiar en mí").
        if (_isUsingMic &&
            attempt != null &&
            !attempt.isCorrect &&
            _holdMs == null)
          TextButton.icon(
            icon: const Icon(Icons.thumb_up_alt_rounded),
            label: Text(l10n.exerciseTrustMe),
            onPressed: () {
              _timer?.cancel();
              _runner.trustLastAnswer();
            },
          )
        else if (_hasSound)
          _ReplayButton(
            label: l10n.exerciseReplay,
            onPressed: state.phase == ExercisePhase.answering ? _replay : null,
          ),
      ],
    );
  }

  /// "Lectura rápida" (RF-15): the note slides toward the clef while
  /// [_fall] runs; after the answer it stays, green or red.
  Widget _staff(ExerciseState state, int target) {
    final attempt = state.phase == ExercisePhase.feedback
        ? state.lastAttempt
        : null;
    // A solid card, so the floating notes of the background never look
    // like notes on the staff.
    return Center(
      child: Container(
        height: 200,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: TonicaColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: AnimatedBuilder(
          animation: _fall,
          builder: (context, _) => StaffView(
            midi: target,
            noteX: 1 - _fall.value,
            noteColor: switch (attempt?.isCorrect) {
              true => TonicaColors.correct,
              false => TonicaColors.wrong,
              null => TonicaColors.amber,
            },
            isNoteVisible: state.phase != ExercisePhase.presenting,
          ),
        ),
      ),
    );
  }

  Widget _holdPrompt(
    AppLocalizations l10n,
    ExerciseState state,
    PlayNoteQuestion question,
  ) {
    final text = Theme.of(context).textTheme;
    final target = question.targetMidi;
    final hold = _hold;
    final attempt = state.phase == ExercisePhase.feedback
        ? state.lastAttempt
        : null;
    final heldMs = switch (state.phase) {
      ExercisePhase.answering => hold?.heldMs ?? 0,
      ExercisePhase.feedback => attempt?.holdMs ?? 0,
      _ => 0,
    };
    // While answering: how far off the target, or which other note the
    // mic hears.
    final heard = state.phase == ExercisePhase.answering
        ? _mic.reading.value?.note
        : null;
    final caption = switch (heard) {
      null => null,
      (:final midi, :final offsetCents) when isSamePitchClass(midi, target) =>
        l10n.exerciseHoldCents(
          '${offsetCents >= 0 ? '+' : '−'}${offsetCents.abs().round()}',
        ),
      (:final midi, offsetCents: _) => l10n.exerciseHoldHearing(
        pitchClassName(midi),
      ),
    };
    final hint = switch (state.phase) {
      ExercisePhase.presenting => l10n.exerciseListen,
      ExercisePhase.answering => l10n.exerciseHoldIt,
      _ when attempt == null => ' ',
      _ => l10n.exerciseHeldFor(_seconds(attempt.holdMs ?? 0)),
    };
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: HoldRing(
              progress: heldMs / _holdMs!,
              isInTune: hold?.isInTune ?? (attempt?.isCorrect ?? false),
              label: pitchClassName(target),
              color: noteColor(target),
              caption: caption,
            ),
          ),
        ),
        Text(hint, style: text.titleLarge, textAlign: TextAlign.center),
        Text(
          _bestHoldMs > 0 ? l10n.exerciseHoldBest(_seconds(_bestHoldMs)) : ' ',
          style: text.bodyMedium?.copyWith(color: TonicaColors.textMuted),
        ),
      ],
    );
  }

  /// 2350 → "2,4" (Spanish decimal comma).
  String _seconds(int ms) =>
      (ms / 1000).toStringAsFixed(1).replaceAll('.', ',');

  Widget _chooseAnswerPrompt(
    AppLocalizations l10n,
    ExerciseState state,
    ChooseAnswerQuestion question,
  ) {
    final text = Theme.of(context).textTheme;
    final attempt = state.phase == ExercisePhase.feedback
        ? state.lastAttempt
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            textForKey(l10n, widget.definition.instructionsKey),
            style: text.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          for (final option in question.options) ...[
            BouncyButton(
              label: textForKey(l10n, optionKey(option)),
              icon: _optionIcon(option),
              disabledColor: switch (attempt) {
                null => null,
                _ when option == question.correctOption => TonicaColors.correct,
                _ when option == attempt.chosenOption => TonicaColors.wrong,
                _ => null,
              },
              onPressed: state.phase == ExercisePhase.answering
                  ? () => _runner.chooseOption(option)
                  : null,
            ),
            const SizedBox(height: 14),
          ],
          _ReplayButton(
            label: l10n.exerciseReplay,
            onPressed: state.phase == ExercisePhase.answering ? _replay : null,
          ),
        ],
      ),
    );
  }

  IconData? _optionIcon(String option) => switch (option) {
    'up' => Icons.north_east_rounded,
    'down' => Icons.south_east_rounded,
    'major' => Icons.wb_sunny_rounded,
    'minor' => Icons.nights_stay_rounded,
    _ => null,
  };

  Widget _instrument(ExerciseState state, PlayNoteQuestion question) {
    final attempt = state.phase == ExercisePhase.feedback
        ? state.lastAttempt
        : null;
    final target = question.targetMidi;
    if (widget.instrument == Instrument.guitar) {
      // After an answer the neck shows where the note lives.
      return SizedBox(
        height: 150,
        child: ValueListenableBuilder(
          valueListenable: _mic.reading,
          builder: (context, reading, _) => FretboardView(
            fretCount: 12,
            marks: [
              if (attempt != null)
                for (final position in guitarPositionsOf(target))
                  FretMark(
                    position: position,
                    color: TonicaColors.correct,
                    label: pitchClassName(target),
                  ),
            ],
            vibratingString: reading?.frequencyHz == null
                ? null
                : nearestGuitarString(reading!.frequencyHz!).stringNumber,
            vibration: reading?.frequencyHz == null ? 0 : 0.6,
          ),
        ),
      );
    }
    final received = attempt?.receivedMidi;
    return SizedBox(
      height: 190,
      child: PianoKeyboardView(
        lowMidi: 60,
        // Reading reaches up to G5 (RF-15).
        highMidi: max(76, _pianoRange?.highMidi ?? 76),
        onNoteDown: _onKey,
        highlights: {
          if (received != null && !attempt!.isCorrect)
            received: TonicaColors.wrong,
          if (attempt != null) target: TonicaColors.correct,
        },
      ),
    );
  }
}

class _ReplayButton extends StatelessWidget {
  const _ReplayButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.volume_up_rounded),
      label: Text(label),
    );
  }
}
