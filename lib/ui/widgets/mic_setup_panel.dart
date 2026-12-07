import 'package:material_ui/material_ui.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';

/// The steps before the mic can listen (RF-02).
enum MicSetupStep { intro, calibrating, denied, failed }

/// Tono explains the mic, measures the room or asks to fix a refusal.
/// Pure UI: the screen that shows it talks to the mic and passes [step].
class MicSetupPanel extends StatelessWidget {
  const MicSetupPanel({required this.step, required this.onEnable, super.key});

  final MicSetupStep step;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (mood, title, body, button) = switch (step) {
      MicSetupStep.intro => (
        MascotMood.listening,
        l10n.micIntroTitle,
        l10n.micIntroBody,
        l10n.micIntroButton,
      ),
      MicSetupStep.calibrating => (
        MascotMood.thinking,
        l10n.micCalibratingTitle,
        l10n.micCalibratingBody,
        null,
      ),
      MicSetupStep.denied => (
        MascotMood.sad,
        l10n.micDeniedTitle,
        l10n.micDeniedBody,
        l10n.micRetryButton,
      ),
      MicSetupStep.failed => (
        MascotMood.sad,
        l10n.micDeniedTitle,
        l10n.micFailedBody,
        l10n.micRetryButton,
      ),
    };
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Mascot(mood: mood, size: 180),
          const SizedBox(height: 20),
          Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(body, style: text.bodyLarge, textAlign: TextAlign.center),
          const SizedBox(height: 28),
          if (button != null)
            BouncyButton(label: button, icon: Icons.mic, onPressed: onEnable)
          else
            const _CalibrationProgress(),
        ],
      ),
    );
  }
}

class _CalibrationProgress extends StatelessWidget {
  const _CalibrationProgress();

  @override
  Widget build(BuildContext context) {
    // Fills in the same 1.5 s the mic needs to measure the room.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, _) => SizedBox(
        width: 56,
        height: 56,
        child: CircularProgressIndicator(value: value, strokeWidth: 6),
      ),
    );
  }
}
