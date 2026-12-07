import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Fires a [ConfettiBurst].
class ConfettiController extends ChangeNotifier {
  List<Color> _colors = const [];
  Offset _origin = const Offset(0.5, 0.5);

  /// Throws confetti in [colors] from [origin] (0–1 of the widget size).
  void burst(List<Color> colors, {Offset origin = const Offset(0.5, 0.5)}) {
    _colors = colors;
    _origin = origin;
    notifyListeners();
  }
}

/// Confetti pieces with gravity and spin: the reward for a right answer.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({required this.controller, super.key});

  final ConfettiController controller;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

typedef _Piece = ({
  Offset origin,
  Offset velocity,
  double spin,
  Color color,
  double size,
});

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const _lifeSeconds = 1.4;
  final math.Random _random = math.Random();
  final List<_Piece> _pieces = [];
  final ValueNotifier<double> _timeSeconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker((elapsed) {
    _timeSeconds.value = elapsed.inMicroseconds / 1e6;
    if (_timeSeconds.value > _lifeSeconds) {
      _ticker.stop();
      _pieces.clear();
      _timeSeconds.value = 0;
    }
  });

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onBurst);
  }

  void _onBurst() {
    final c = widget.controller;
    _pieces.clear();
    for (var i = 0; i < 36; i++) {
      final angle = -math.pi / 2 + (_random.nextDouble() - 0.5) * math.pi * 1.2;
      final speed = 380 + _random.nextDouble() * 420;
      _pieces.add((
        origin: c._origin,
        velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
        spin: (_random.nextDouble() - 0.5) * 18,
        color: c._colors[i % c._colors.length],
        size: 6 + _random.nextDouble() * 6,
      ));
    }
    if (_ticker.isActive) _ticker.stop();
    _timeSeconds.value = 0;
    _ticker.start().ignore();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onBurst);
    _ticker.dispose();
    _timeSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(_timeSeconds, _pieces),
      ),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.timeSeconds, this.pieces) : super(repaint: timeSeconds);

  final ValueNotifier<double> timeSeconds;
  final List<_Piece> pieces;

  static const _gravity = 900.0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = timeSeconds.value;
    if (pieces.isEmpty || t == 0) return;
    final opacity = (1 - t / _ConfettiBurstState._lifeSeconds).clamp(0.0, 1.0);
    for (final p in pieces) {
      final start = Offset(p.origin.dx * size.width, p.origin.dy * size.height);
      final position =
          start + p.velocity * t + Offset(0, 0.5 * _gravity * t * t);
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(p.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          Paint()..color = p.color.withValues(alpha: opacity),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
