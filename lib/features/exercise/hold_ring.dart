import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// "Duelo de afinación" (RF-13): a ring that fills while the note is held
/// in tune and drains when it drifts. [progress] is 0–1 of the target
/// hold; the ring glows green while [isInTune].
class HoldRing extends StatelessWidget {
  const HoldRing({
    required this.progress,
    required this.isInTune,
    required this.label,
    required this.color,
    this.caption,
    super.key,
  });

  final double progress;
  final bool isInTune;
  final String label;
  final Color color;

  /// Under the note: how far off it is ("+12 cents").
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return TweenAnimationBuilder<double>(
      // Eases between readings (~23 ms apart) so the ring flows.
      tween: Tween(end: progress.clamp(0, 1)),
      duration: const Duration(milliseconds: 120),
      // Center lets AspectRatio keep the ring round in any box.
      builder: (context, value, _) => Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: _RingPainter(
              progress: value,
              color: isInTune ? TonicaColors.correct : TonicaColors.amber,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: isInTune ? 1.15 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      label,
                      style: text.displaySmall?.copyWith(color: color),
                    ),
                  ),
                  Text(
                    caption ?? ' ',
                    style: text.titleMedium?.copyWith(
                      color: TonicaColors.textMuted,
                    ),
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

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke);
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = TonicaColors.surfaceHigh,
    );
    if (progress <= 0) return;
    // A soft glow under the filled arc, then the arc.
    canvas
      ..drawArc(
        arcRect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 2
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawArc(
        arcRect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
