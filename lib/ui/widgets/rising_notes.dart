import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// Tells a [RisingNotes] widget to release a bubble.
class RisingNotesController extends ChangeNotifier {
  final List<({String label, Color color})> _pending = [];

  void emit(String label, Color color) {
    _pending.add((label: label, color: color));
    notifyListeners();
  }
}

/// Colored note bubbles that float up and fade: every note played on any
/// input leaves a visible trace. Used by the keyboard and the games.
class RisingNotes extends StatefulWidget {
  const RisingNotes({required this.controller, super.key});

  final RisingNotesController controller;

  @override
  State<RisingNotes> createState() => _RisingNotesState();
}

typedef _Bubble = ({
  String label,
  Color color,
  double startSeconds,
  double x,
  double sway,
});

class _RisingNotesState extends State<RisingNotes>
    with SingleTickerProviderStateMixin {
  static const _lifeSeconds = 2.2;
  final List<_Bubble> _bubbles = [];
  final math.Random _random = math.Random();
  final ValueNotifier<double> _timeSeconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker((elapsed) {
    _timeSeconds.value = elapsed.inMicroseconds / 1e6;
    _bubbles.removeWhere(
      (b) => _timeSeconds.value - b.startSeconds > _lifeSeconds,
    );
    if (_bubbles.isEmpty) _ticker.stop();
  });

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onEmit);
  }

  void _onEmit() {
    if (!_ticker.isActive) {
      _timeSeconds.value = 0;
      _bubbles.clear();
      _ticker.start().ignore();
    }
    for (final p in widget.controller._pending) {
      _bubbles.add((
        label: p.label,
        color: p.color,
        startSeconds: _timeSeconds.value,
        x: 0.15 + _random.nextDouble() * 0.7,
        sway: _random.nextDouble() * math.pi * 2,
      ));
    }
    widget.controller._pending.clear();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onEmit);
    _ticker.dispose();
    _timeSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _BubblesPainter(_timeSeconds, _bubbles),
        ),
      ),
    );
  }
}

class _BubblesPainter extends CustomPainter {
  _BubblesPainter(this.timeSeconds, this.bubbles) : super(repaint: timeSeconds);

  final ValueNotifier<double> timeSeconds;
  final List<_Bubble> bubbles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in bubbles) {
      final age = timeSeconds.value - b.startSeconds;
      final progress = (age / _RisingNotesState._lifeSeconds).clamp(0.0, 1.0);
      // Pops in fast (easeOutBack), then floats up and fades.
      final pop = Curves.easeOutBack.transform(math.min(age / 0.25, 1));
      final radius = 26 * pop;
      final center = Offset(
        b.x * size.width + math.sin(age * 3 + b.sway) * 14,
        size.height * (0.85 - 0.75 * Curves.easeOut.transform(progress)),
      );
      final opacity = 1 - Curves.easeIn.transform(progress);
      canvas
        ..drawCircle(
          center,
          radius + 8,
          Paint()..color = b.color.withValues(alpha: 0.25 * opacity),
        )
        ..drawCircle(
          center,
          radius,
          Paint()..color = b.color.withValues(alpha: opacity),
        );
      final text = TextPainter(
        text: TextSpan(
          text: b.label,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w900,
            fontSize: 15 * pop,
            color: TonicaColors.night.withValues(alpha: opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, center - Offset(text.width / 2, text.height / 2))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_BubblesPainter oldDelegate) => false;
}
