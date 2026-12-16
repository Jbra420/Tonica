import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/game_stage/game_feedback.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/confetti_burst.dart';
import 'package:tonica/ui/widgets/stage_background.dart';

export 'package:tonica/ui/game_stage/game_feedback.dart';

/// The frame every game shares: progress, streak flame, Tono, a prompt
/// area, the instrument and the feedback effects. A game only fills
/// [prompt] and [instrument] and calls [feedback].
class GameStage extends StatefulWidget {
  const GameStage({
    required this.results,
    required this.questionIndex,
    required this.streak,
    required this.mood,
    required this.prompt,
    required this.feedback,
    required this.onClose,
    this.instrument,
    this.lives,
    super.key,
  });

  /// One entry per question: true/false when answered, null when not yet.
  final List<bool?> results;
  final int questionIndex;
  final int streak;
  final MascotMood mood;
  final Widget prompt;
  final Widget? instrument;
  final GameFeedbackController feedback;
  final VoidCallback onClose;

  /// Hearts left and in total, for games with lives (RF-12).
  final ({int left, int total})? lives;

  @override
  State<GameStage> createState() => _GameStageState();
}

class _GameStageState extends State<GameStage> with TickerProviderStateMixin {
  final ConfettiController _confetti = ConfettiController();
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _xpPop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  Color _flashColor = TonicaColors.correct;

  @override
  void initState() {
    super.initState();
    widget.feedback.addListener(_onFeedback);
  }

  @override
  void didUpdateWidget(GameStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedback != widget.feedback) {
      oldWidget.feedback.removeListener(_onFeedback);
      widget.feedback.addListener(_onFeedback);
    }
  }

  void _onFeedback() {
    switch (widget.feedback.kind) {
      case FeedbackKind.correct:
        HapticFeedback.lightImpact().ignore();
        _flashColor = TonicaColors.correct;
        _confetti.burst([
          ...widget.feedback.colors,
          TonicaColors.amber,
          TonicaColors.correct,
        ], origin: const Offset(0.5, 0.4));
        _xpPop.forward(from: 0).ignore();
      case FeedbackKind.wrong:
        HapticFeedback.heavyImpact().ignore();
        _flashColor = TonicaColors.wrong;
        _shake.forward(from: 0).ignore();
      case null:
        return;
    }
    _flash.forward(from: 0).ignore();
  }

  @override
  void dispose() {
    widget.feedback.removeListener(_onFeedback);
    _confetti.dispose();
    _flash.dispose();
    _shake.dispose();
    _xpPop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _shake,
                builder: (context, child) => Transform.translate(
                  // A damped side-to-side wobble.
                  offset: Offset(
                    math.sin(_shake.value * math.pi * 6) *
                        14 *
                        (1 - _shake.value),
                    0,
                  ),
                  child: child,
                ),
                child: Column(
                  children: [
                    _TopBar(
                      results: widget.results,
                      questionIndex: widget.questionIndex,
                      streak: widget.streak,
                      onClose: widget.onClose,
                    ),
                    if (widget.lives case final lives?)
                      _Hearts(left: lives.left, total: lives.total),
                    Expanded(
                      child: Column(
                        children: [
                          Mascot(mood: widget.mood, size: 110),
                          Expanded(child: Center(child: widget.prompt)),
                        ],
                      ),
                    ),
                    if (widget.instrument != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                        child: widget.instrument,
                      ),
                  ],
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _flash,
                    builder: (context, _) => DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          radius: 1.1,
                          colors: [
                            Colors.transparent,
                            _flashColor.withValues(
                              alpha:
                                  0.45 * (1 - _flash.value) * _flash.value * 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: ConfettiBurst(controller: _confetti)),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _xpPop,
                    builder: (context, _) {
                      final t = _xpPop.value;
                      if (t == 0 || t == 1) return const SizedBox.shrink();
                      return Align(
                        alignment: Alignment(0, -0.2 - t * 0.35),
                        child: Opacity(
                          opacity: (1 - t).clamp(0, 1),
                          child: Transform.scale(
                            scale: Curves.elasticOut.transform(
                              math.min(t * 2, 1),
                            ),
                            child: Text(
                              l10n.gameXp(widget.feedback.xp),
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: TonicaColors.amber),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.results,
    required this.questionIndex,
    required this.streak,
    required this.onClose,
  });

  final List<bool?> results;
  final int questionIndex;
  final int streak;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < results.length; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: i == questionIndex ? 12 : 8,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: switch (results[i]) {
                          true => TonicaColors.correct,
                          false => TonicaColors.wrong,
                          null =>
                            i == questionIndex
                                ? TonicaColors.amber
                                : TonicaColors.surfaceHigh,
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            label: l10n.gameStreak(streak),
            excludeSemantics: true,
            child: TweenAnimationBuilder<double>(
              // Restarts (pops) every time the streak changes.
              key: ValueKey(streak),
              tween: Tween(begin: 1.5, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Row(
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: streak > 0
                        ? TonicaColors.amberDeep
                        : TonicaColors.textMuted,
                  ),
                  Text(
                    '$streak',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: streak > 0
                          ? TonicaColors.amber
                          : TonicaColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One heart per life; a lost heart shrinks and greys out with a bounce.
class _Hearts extends StatelessWidget {
  const _Hearts({required this.left, required this.total});

  final int left;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).gameLives(left),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            TweenAnimationBuilder<double>(
              // A new key when this heart is lost replays the animation.
              key: ValueKey((i, i < left)),
              tween: Tween(begin: i < left ? 1 : 1.6, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  i < left
                      ? Icons.favorite_rounded
                      : Icons.heart_broken_rounded,
                  size: 22,
                  color: i < left
                      ? TonicaColors.wrong
                      : TonicaColors.surfaceHigh,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
