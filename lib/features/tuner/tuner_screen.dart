import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/pitch_tracker.dart';
import 'package:tonica/core/music/guitar_tuning.dart';
import 'package:tonica/core/music/pitch.dart';
import 'package:tonica/features/tuner/cents_gauge.dart';
import 'package:tonica/instruments/fretboard/fretboard_view.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/debug_latency_badge.dart';
import 'package:tonica/ui/widgets/mic_setup_panel.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// Chromatic tuner with a string guide (RF-03).
class TunerScreen extends StatefulWidget {
  const TunerScreen({this.onDone, super.key});

  /// Inside the daily session (RF-09): shows "Ya afiné" to move on.
  final VoidCallback? onDone;

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen> {
  late final MicInput _mic = Inject.of<MicInput>(context);
  MicSetupStep? _setupStep = MicSetupStep.intro;
  bool _isListening = false;

  /// When the note entered the ±5 cents zone; "in tune" after 400 ms.
  int? _inZoneSinceMs;
  bool _isInTune = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mic.isCalibrated && !_isListening) _listen().ignore();
  }

  Future<void> _enableMic() async {
    if (!await _mic.requestPermission()) {
      setState(() => _setupStep = MicSetupStep.denied);
      return;
    }
    setState(() => _setupStep = MicSetupStep.calibrating);
    await _mic.calibrate();
    if (mounted) await _listen();
  }

  Future<void> _listen() async {
    _isListening = true;
    _mic.reading.addListener(_onReading);
    await _mic.start();
    if (!mounted) return;
    setState(() {
      _setupStep = switch (_mic.status.value) {
        MicStatus.denied => MicSetupStep.denied,
        MicStatus.failed => MicSetupStep.failed,
        _ => null,
      };
    });
  }

  void _onReading() {
    final reading = _mic.reading.value;
    final note = reading?.note;
    final isInZone = note != null && note.offsetCents.abs() <= 5;
    final nowMs = reading?.timestampMs ?? 0;
    if (!isInZone) {
      _inZoneSinceMs = null;
    } else {
      _inZoneSinceMs ??= nowMs;
    }
    final isInTune = isInZone && nowMs - _inZoneSinceMs! >= 400;
    if (isInTune && !_isInTune) HapticFeedback.mediumImpact().ignore();
    if (isInTune != _isInTune) setState(() => _isInTune = isInTune);
  }

  @override
  void dispose() {
    if (_isListening) {
      _mic.reading.removeListener(_onReading);
      _mic.stop().ignore();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final step = _setupStep;
    return TonicaScaffold(
      title: l10n.tunerTitle,
      actions: [
        if (widget.onDone case final onDone?)
          TextButton(onPressed: onDone, child: Text(l10n.sessionTuneDone)),
      ],
      body: step != null
          ? Center(
              child: SingleChildScrollView(
                child: MicSetupPanel(step: step, onEnable: _enableMic),
              ),
            )
          : ValueListenableBuilder<PitchReading?>(
              valueListenable: _mic.reading,
              builder: (context, reading, _) => _TunerBody(
                reading: reading,
                isInTune: _isInTune,
                noiseFloorDb: _mic.noiseFloorDb,
                latencyLastMs: _mic.latencyLog.lastMs,
                latencyP95Ms: _mic.latencyLog.p95Ms,
              ),
            ),
    );
  }
}

class _TunerBody extends StatelessWidget {
  const _TunerBody({
    required this.reading,
    required this.isInTune,
    required this.noiseFloorDb,
    required this.latencyLastMs,
    required this.latencyP95Ms,
  });

  final PitchReading? reading;
  final bool isInTune;
  final double noiseFloorDb;
  final int? latencyLastMs;
  final int? latencyP95Ms;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final note = reading?.note;
    final frequencyHz = reading?.frequencyHz;
    final string = frequencyHz == null
        ? null
        : nearestGuitarString(frequencyHz);
    // 0 at the noise floor, 1 when 40 dB above it.
    final loudness = reading == null
        ? 0.0
        : ((reading!.levelDb - noiseFloorDb) / 40).clamp(0, 1).toDouble();

    final hint = note == null
        ? l10n.tunerPlayPrompt
        : isInTune
        ? l10n.tunerInTune
        : note.offsetCents < 0
        ? l10n.tunerTooLow
        : l10n.tunerTooHigh;

    final mood = isInTune
        ? MascotMood.happy
        : note != null
        ? MascotMood.listening
        : MascotMood.idle;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NoteName(midi: note?.midi),
              Text(
                note == null ? ' ' : l10n.tunerCents(_signed(note.offsetCents)),
                style: text.titleMedium?.copyWith(
                  color: TonicaColors.textMuted,
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: CentsGauge(
                  offsetCents: note?.offsetCents,
                  isInTune: isInTune,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Mascot(mood: mood, size: 84),
                  const SizedBox(width: 8),
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        hint,
                        key: ValueKey(hint),
                        style: text.titleLarge?.copyWith(
                          color: isInTune
                              ? TonicaColors.correct
                              : TonicaColors.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: FretboardView(
                  fretCount: 0,
                  highlightedString: string?.stringNumber,
                  vibratingString: string?.stringNumber,
                  vibration: loudness,
                ),
              ),
              if (string != null)
                Text(
                  l10n.tunerStringLabel(string.stringNumber),
                  style: text.labelLarge,
                ),
              DebugLatencyBadge(lastMs: latencyLastMs, p95Ms: latencyP95Ms),
            ],
          ),
        ),
      ),
    );
  }
}

/// "+12" or "−7": the sign tells which way to turn the peg.
String _signed(double cents) {
  final rounded = cents.round();
  if (rounded == 0) return '0';
  return rounded > 0 ? '+$rounded' : '−${-rounded}';
}

/// "La" big and colored, "A4" small: the note changes with a pop.
class _NoteName extends StatelessWidget {
  const _NoteName({required this.midi});

  final int? midi;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final midi = this.midi;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: Tween<double>(begin: 0.6, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: Column(
        key: ValueKey(midi),
        children: [
          Text(
            midi == null ? '–' : pitchClassName(midi),
            style: text.displayLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: midi == null ? TonicaColors.textMuted : noteColor(midi),
            ),
          ),
          Text(
            midi == null ? ' ' : noteName(midi, naming: NoteNaming.letters),
            style: text.titleMedium?.copyWith(color: TonicaColors.textMuted),
          ),
        ],
      ),
    );
  }
}
