import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/data/profile_repository.dart';
import 'package:tonica/instruments/fretboard/fretboard_view.dart';
import 'package:tonica/instruments/piano_keyboard/piano_keyboard_view.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/mic_setup_panel.dart';
import 'package:tonica/ui/widgets/stage_background.dart';

enum _Step { welcome, instrument, level, mic, done }

/// First run (RF-01, RF-02): Tono says hello, the player picks an
/// instrument and a level, allows the mic and Tono measures the room.
/// Also reopened from home to change instrument or level.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final ProfileRepository _profiles = Inject.of<ProfileRepository>(
    context,
  );
  late final MicInput _mic = Inject.of<MicInput>(context);
  late final Profile? _existing = _profiles.current.value;
  late _Step _step = _existing == null ? _Step.welcome : _Step.instrument;
  late Instrument? _instrument = _existing?.instrument;
  late SkillLevel? _level = _existing?.level;
  MicSetupStep _micStep = MicSetupStep.intro;

  void _go(_Step step) => setState(() => _step = step);

  void _afterLevel() =>
      _go(_mic.isCalibrated || _existing != null ? _Step.done : _Step.mic);

  Future<void> _enableMic() async {
    if (!await _mic.requestPermission()) {
      setState(() => _micStep = MicSetupStep.denied);
      return;
    }
    setState(() => _micStep = MicSetupStep.calibrating);
    await _mic.calibrate();
    if (mounted) _go(_Step.done);
  }

  Future<void> _finish() async {
    await _profiles.save(
      Profile(
        instrument: _instrument!,
        level: _level!,
        createdAtMs:
            _existing?.createdAtMs ?? DateTime.now().millisecondsSinceEpoch,
        noiseFloorDb: _mic.isCalibrated
            ? _mic.noiseFloorDb
            : _existing?.noiseFloorDb,
        reminderMinutes: _existing?.reminderMinutes,
      ),
    );
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _StepDots(count: _Step.values.length, current: _step.index),
              Expanded(
                // Each step slides in from the right and fades.
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.25, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: _buildStep(l10n),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(AppLocalizations l10n) {
    switch (_step) {
      case _Step.welcome:
        return _StepLayout(
          mood: MascotMood.celebrate,
          title: l10n.onboardingWelcomeTitle,
          body: Text(
            l10n.onboardingWelcomeBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          action: BouncyButton(
            label: l10n.onboardingStart,
            onPressed: () => _go(_Step.instrument),
          ),
        );
      case _Step.instrument:
        return _StepLayout(
          mood: _instrument == null ? MascotMood.thinking : MascotMood.happy,
          title: l10n.onboardingInstrumentTitle,
          body: Row(
            children: [
              for (final instrument in Instrument.values)
                Expanded(
                  child: _ChoiceCard(
                    isSelected: _instrument == instrument,
                    onTap: () => setState(() => _instrument = instrument),
                    title: switch (instrument) {
                      Instrument.guitar => l10n.instrumentGuitar,
                      Instrument.piano => l10n.instrumentPiano,
                    },
                    // The real instruments, small and still, as pictures.
                    picture: IgnorePointer(
                      child: SizedBox(
                        height: 90,
                        child: switch (instrument) {
                          Instrument.guitar => const FretboardView(
                            fretCount: 3,
                          ),
                          Instrument.piano => PianoKeyboardView(
                            lowMidi: 60,
                            highMidi: 67,
                            onNoteDown: (_) {},
                            showLabels: false,
                          ),
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
          action: BouncyButton(
            label: l10n.onboardingContinue,
            onPressed: _instrument == null ? null : () => _go(_Step.level),
          ),
        );
      case _Step.level:
        return _StepLayout(
          mood: _level == null ? MascotMood.thinking : MascotMood.happy,
          title: l10n.onboardingLevelTitle,
          body: Column(
            children: [
              for (final level in SkillLevel.values)
                _ChoiceCard(
                  isSelected: _level == level,
                  onTap: () => setState(() => _level = level),
                  title: switch (level) {
                    SkillLevel.beginner => l10n.levelBeginner,
                    SkillLevel.intermediate => l10n.levelIntermediate,
                    SkillLevel.advanced => l10n.levelAdvanced,
                  },
                  subtitle: switch (level) {
                    SkillLevel.beginner => l10n.levelBeginnerBody,
                    SkillLevel.intermediate => l10n.levelIntermediateBody,
                    SkillLevel.advanced => l10n.levelAdvancedBody,
                  },
                  picture: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i <= level.index; i++)
                        const Icon(
                          Icons.music_note_rounded,
                          color: TonicaColors.amber,
                        ),
                    ],
                  ),
                ),
            ],
          ),
          action: BouncyButton(
            label: l10n.onboardingContinue,
            onPressed: _level == null ? null : _afterLevel,
          ),
        );
      case _Step.mic:
        return SingleChildScrollView(
          child: Column(
            children: [
              MicSetupPanel(step: _micStep, onEnable: _enableMic),
              if (_micStep != MicSetupStep.calibrating)
                TextButton(
                  onPressed: () => _go(_Step.done),
                  child: Text(l10n.onboardingSkipMic),
                ),
            ],
          ),
        );
      case _Step.done:
        return _StepLayout(
          mood: MascotMood.celebrate,
          title: l10n.onboardingDoneTitle,
          body: Text(
            l10n.onboardingDoneBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          action: BouncyButton(
            label: l10n.onboardingDoneButton,
            icon: Icons.play_arrow_rounded,
            onPressed: _finish,
          ),
        );
    }
  }
}

/// Tono on top, a title, the step's content and one main button.
class _StepLayout extends StatelessWidget {
  const _StepLayout({
    required this.mood,
    required this.title,
    required this.body,
    required this.action,
  });

  final MascotMood mood;
  final String title;
  final Widget body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Mascot(mood: mood, size: 150),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              body,
              const SizedBox(height: 28),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

/// A big tappable card that lifts and glows when chosen.
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.isSelected,
    required this.onTap,
    required this.title,
    required this.picture,
    this.subtitle,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final String title;
  final String? subtitle;
  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: isSelected ? 1.03 : 1,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: double.infinity,
            margin: const EdgeInsets.all(6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? TonicaColors.surfaceHigh
                  : TonicaColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected ? TonicaColors.amber : TonicaColors.outline,
                width: isSelected ? 3 : 1,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: TonicaColors.amber.withValues(alpha: 0.35),
                    blurRadius: 18,
                  ),
              ],
            ),
            child: Column(
              children: [
                picture,
                const SizedBox(height: 10),
                Text(title, style: text.titleMedium),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: TonicaColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: i == current ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: i <= current
                    ? TonicaColors.amber
                    : TonicaColors.surfaceHigh,
              ),
            ),
        ],
      ),
    );
  }
}
