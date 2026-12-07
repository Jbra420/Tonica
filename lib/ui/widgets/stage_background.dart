import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// The night stage behind every screen: a gradient with faint notes that
/// float up slowly, so the app always feels alive.
class StageBackground extends StatefulWidget {
  const StageBackground({required this.child, super.key});

  final Widget child;

  @override
  State<StageBackground> createState() => _StageBackgroundState();
}

class _StageBackgroundState extends State<StageBackground>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _timeSeconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _timeSeconds.value = elapsed.inMilliseconds / 1000,
  );

  @override
  void initState() {
    super.initState();
    // Never-ending animation: widget tests must use `pump(duration)`,
    // because `pumpAndSettle` would wait forever.
    _ticker.start().ignore();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _timeSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: TonicaColors.background),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _FloatingNotesPainter(_timeSeconds)),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _FloatingNotesPainter extends CustomPainter {
  _FloatingNotesPainter(this.timeSeconds) : super(repaint: timeSeconds);

  final ValueNotifier<double> timeSeconds;
  static const _count = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final t = timeSeconds.value;
    for (var i = 0; i < _count; i++) {
      // Fixed pseudo-random lane, speed and size per note.
      final seed = math.sin(i * 12.9898) * 43758.5453;
      final random = seed - seed.floorToDouble();
      final x = (i + 0.5) / _count * size.width + math.sin(t * 0.3 + i) * 12;
      final speed = 8 + random * 14;
      final travel = size.height + 60;
      final y = size.height + 30 - ((t * speed + random * travel) % travel);
      final radius = 3 + random * 4;
      final color = noteColor(i * 5).withValues(alpha: 0.10 + random * 0.08);
      _paintNote(canvas, Offset(x, y), radius, color);
    }
  }

  void _paintNote(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()..color = color;
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2.6,
          height: radius * 2,
        ),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(
          center.dx + radius * 1.1,
          center.dy - radius * 5,
          radius * 0.35,
          radius * 5,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(_FloatingNotesPainter oldDelegate) => false;
}
