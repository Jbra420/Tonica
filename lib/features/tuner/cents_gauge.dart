import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// Half-dial from −50 to +50 cents. The needle moves like a pendulum on
/// a spring toward [offsetCents], so it feels physical and does not
/// jitter with every reading. The center zone (±[inTuneCents]) glows
/// green when [isInTune].
class CentsGauge extends StatefulWidget {
  const CentsGauge({
    required this.offsetCents,
    required this.isInTune,
    this.inTuneCents = 5,
    super.key,
  });

  /// Null when there is no note: the needle rests at 0 and dims.
  final double? offsetCents;
  final bool isInTune;
  final double inTuneCents;

  @override
  State<CentsGauge> createState() => _CentsGaugeState();
}

class _CentsGaugeState extends State<CentsGauge>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _needleCents = ValueNotifier(0);
  double _velocity = 0;
  Duration _lastTick = Duration.zero;
  late final Ticker _ticker = createTicker(_step);

  // Spring constants: stiff enough to follow a string in ~150 ms, damped
  // enough to settle with one small overshoot.
  static const _stiffness = 260.0;
  static const _damping = 24.0;

  @override
  void initState() {
    super.initState();
    _ticker.start().ignore();
  }

  void _step(Duration elapsed) {
    final dt = math.min((elapsed - _lastTick).inMicroseconds / 1e6, 1 / 30);
    _lastTick = elapsed;
    final target = (widget.offsetCents ?? 0).clamp(-50, 50).toDouble();
    final force =
        _stiffness * (target - _needleCents.value) - _damping * _velocity;
    _velocity += force * dt;
    _needleCents.value += _velocity * dt;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _needleCents.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2,
      child: CustomPaint(
        painter: _GaugePainter(
          needleCents: _needleCents,
          hasNote: widget.offsetCents != null,
          isInTune: widget.isInTune,
          inTuneCents: widget.inTuneCents,
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.needleCents,
    required this.hasNote,
    required this.isInTune,
    required this.inTuneCents,
  }) : super(repaint: needleCents);

  final ValueNotifier<double> needleCents;
  final bool hasNote;
  final bool isInTune;
  final double inTuneCents;

  // −50 cents points left (π), +50 right (2π), 0 straight up (1.5π).
  double _angleOf(double cents) => math.pi * 1.5 + cents / 50 * math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.95);
    final radius = math.min(size.width / 2, size.height) * 0.88;
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      arcRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          startAngle: math.pi,
          colors: [
            TonicaColors.wrong,
            TonicaColors.amber,
            TonicaColors.correct,
            TonicaColors.amber,
            TonicaColors.wrong,
          ],
          stops: [0.0, 0.35, 0.5, 0.65, 1.0],
        ).createShader(arcRect),
    );

    final zoneSweep = inTuneCents / 50 * math.pi / 2;
    canvas.drawArc(
      arcRect,
      math.pi * 1.5 - zoneSweep,
      zoneSweep * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isInTune ? 30 : 20
        ..strokeCap = StrokeCap.round
        ..color = TonicaColors.correct.withValues(alpha: isInTune ? 0.9 : 0.35)
        ..maskFilter = isInTune
            ? const MaskFilter.blur(BlurStyle.solid, 10)
            : null,
    );

    final tick = Paint()
      ..color = TonicaColors.textMuted
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var cents = -50; cents <= 50; cents += 10) {
      final angle = _angleOf(cents.toDouble());
      final direction = Offset(math.cos(angle), math.sin(angle));
      final length = cents == 0 ? 18 : 10;
      canvas.drawLine(
        center + direction * (radius - 22),
        center + direction * (radius - 22 - length),
        tick,
      );
    }

    final angle = _angleOf(needleCents.value.clamp(-55, 55));
    final tip = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    final needleColor = !hasNote
        ? TonicaColors.textMuted.withValues(alpha: 0.4)
        : isInTune
        ? TonicaColors.correct
        : TonicaColors.text;
    canvas
      ..drawLine(
        center,
        tip,
        Paint()
          ..color = needleColor
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(center, 11, Paint()..color = needleColor)
      ..drawCircle(center, 5, Paint()..color = TonicaColors.night);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.hasNote != hasNote || old.isInTune != isInTune;
}
