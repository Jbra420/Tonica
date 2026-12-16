import 'package:material_ui/material_ui.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/stage_background.dart';

/// End of a session: stars pop in one by one, then the numbers.
class SessionResults extends StatelessWidget {
  const SessionResults({
    required this.stars,
    required this.correct,
    required this.total,
    required this.xp,
    required this.bestStreak,
    required this.onExit,
    this.isOutOfLives = false,
    this.onRepeat,
    this.onNext,
    super.key,
  });

  final int stars;
  final int correct;
  final int total;
  final int xp;
  final int bestStreak;

  /// The game ended early because every life was lost.
  final bool isOutOfLives;

  /// "Otra vez"; hidden when [onNext] is given.
  final VoidCallback? onRepeat;

  /// "Siguiente": the next step of the daily session (RF-09).
  final VoidCallback? onNext;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final title = isOutOfLives
        ? l10n.resultsOutOfLives
        : switch (stars) {
            3 => l10n.resultsTitle3,
            2 => l10n.resultsTitle2,
            1 => l10n.resultsTitle1,
            _ => l10n.resultsTitle0,
          };
    return StageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Mascot(
                    mood: stars >= 2
                        ? MascotMood.celebrate
                        : stars == 1
                        ? MascotMood.happy
                        : MascotMood.sad,
                    size: 170,
                  ),
                  const SizedBox(height: 8),
                  Text(title, style: text.headlineMedium),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        _Star(index: i, isLit: i < stars),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.resultsScore(correct, total),
                    style: text.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.resultsXp(xp),
                    style: text.titleMedium?.copyWith(
                      color: TonicaColors.amber,
                    ),
                  ),
                  Text(
                    l10n.resultsBestStreak(bestStreak),
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  if (onNext case final onNext?)
                    BouncyButton(
                      label: l10n.sessionNext,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: onNext,
                    )
                  else if (onRepeat case final onRepeat?)
                    BouncyButton(
                      label: l10n.resultsRepeat,
                      icon: Icons.replay,
                      onPressed: onRepeat,
                    ),
                  const SizedBox(height: 14),
                  BouncyButton(
                    label: l10n.resultsExit,
                    color: TonicaColors.surfaceHigh,
                    foregroundColor: TonicaColors.text,
                    onPressed: onExit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.index, required this.isLit});

  final int index;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    // Each star waits for the previous one, then pops with a wobble.
    final delay = 0.25 * index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 700 + 250 * index),
      builder: (context, t, _) {
        final local = ((t * (0.7 + 0.25 * index) - delay) / 0.7).clamp(
          0.0,
          1.0,
        );
        final scale = Curves.elasticOut.transform(local);
        return Padding(
          padding: EdgeInsets.only(
            left: 6,
            right: 6,
            bottom: index == 1 ? 18 : 0,
          ),
          child: Transform.scale(
            scale: 0.4 + 0.6 * scale,
            child: Icon(
              Icons.star_rounded,
              size: index == 1 ? 72 : 56,
              color: isLit ? TonicaColors.amber : TonicaColors.surfaceHigh,
            ),
          ),
        );
      },
    );
  }
}
