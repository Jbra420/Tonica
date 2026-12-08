import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:tonica/core/music/piano.dart';
import 'package:tonica/core/music/pitch.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// A piano keyboard drawn with `CustomPainter` (RF-05).
///
/// Multitouch: every finger plays its own key, and sliding a finger
/// plays each key it enters (glissando). Keys glow in their note color
/// with a ripple. [highlights] colors keys from outside (a game target,
/// a MIDI key pressed, right or wrong answers).
class PianoKeyboardView extends StatefulWidget {
  const PianoKeyboardView({
    required this.lowMidi,
    required this.highMidi,
    this.onNoteDown,
    this.highlights = const {},
    this.showLabels = true,
    super.key,
  }) : assert(lowMidi < highMidi, 'empty range');

  final int lowMidi;
  final int highMidi;
  final ValueChanged<int>? onNoteDown;
  final Map<int, Color> highlights;

  /// Shows "Do", "Re"… on the white keys.
  final bool showLabels;

  @override
  State<PianoKeyboardView> createState() => PianoKeyboardViewState();
}

class PianoKeyboardViewState extends State<PianoKeyboardView>
    with SingleTickerProviderStateMixin {
  final Map<int, int> _midiByPointer = {};
  final List<({int midi, double startSeconds})> _ripples = [];
  final ValueNotifier<double> _timeSeconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker((elapsed) {
    _timeSeconds.value = elapsed.inMicroseconds / 1e6;
    _ripples.removeWhere((r) => _timeSeconds.value - r.startSeconds > 0.6);
    if (_ripples.isEmpty && _midiByPointer.isEmpty) _ticker.stop();
  });

  static const blackKeyHeightRatio = 0.62;

  /// Shows a key as pressed from outside (e.g. a MIDI keyboard).
  void flash(int midi) => _addRipple(midi);

  void _addRipple(int midi) {
    _ripples.add((midi: midi, startSeconds: _timeSeconds.value));
    if (!_ticker.isActive) {
      _timeSeconds.value = 0;
      _ripples
        ..clear()
        ..add((midi: midi, startSeconds: 0));
      _ticker.start().ignore();
    }
  }

  /// The key under [position] in a keyboard of [size], or null.
  int? midiAt(Offset position, Size size) {
    final whites = whiteKeysIn(widget.lowMidi, widget.highMidi);
    final whiteWidth = size.width / whites.length;
    if (position.dy < size.height * blackKeyHeightRatio) {
      for (var m = widget.lowMidi; m <= widget.highMidi; m++) {
        if (!isBlackKey(m)) continue;
        final rect = _blackKeyRect(m, whiteWidth, size.height);
        if (rect.contains(position)) return m;
      }
    }
    final index = (position.dx / whiteWidth).floor();
    if (index < 0 || index >= whites.length) return null;
    return whites[index];
  }

  Rect _blackKeyRect(int midi, double whiteWidth, double height) {
    final x = whiteKeysBefore(midi, widget.lowMidi) * whiteWidth;
    final width = whiteWidth * 0.62;
    return Rect.fromLTWH(x - width / 2, 0, width, height * blackKeyHeightRatio);
  }

  void _press(int pointer, Offset position, Size size) {
    final midi = midiAt(position, size);
    if (midi == null || _midiByPointer[pointer] == midi) return;
    _midiByPointer[pointer] = midi;
    HapticFeedback.selectionClick().ignore();
    _addRipple(midi);
    widget.onNoteDown?.call(midi);
    setState(() {});
  }

  void _release(int pointer) {
    if (_midiByPointer.remove(pointer) != null) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    _timeSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final whites = whiteKeysIn(widget.lowMidi, widget.highMidi);
    return Semantics(
      label: '${noteName(widget.lowMidi)}–${noteName(widget.highMidi)}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          // `Listener` sees raw pointers, so several fingers work at
          // once (a GestureDetector would pick one gesture).
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => _press(e.pointer, e.localPosition, size),
            onPointerMove: (e) => _press(e.pointer, e.localPosition, size),
            onPointerUp: (e) => _release(e.pointer),
            onPointerCancel: (e) => _release(e.pointer),
            child: CustomPaint(
              size: size,
              painter: _KeyboardPainter(
                timeSeconds: _timeSeconds,
                lowMidi: widget.lowMidi,
                highMidi: widget.highMidi,
                whiteKeys: whites,
                pressed: _midiByPointer.values.toSet(),
                ripples: _ripples,
                highlights: widget.highlights,
                showLabels: widget.showLabels,
                blackKeyRect: _blackKeyRect,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _KeyboardPainter extends CustomPainter {
  _KeyboardPainter({
    required this.timeSeconds,
    required this.lowMidi,
    required this.highMidi,
    required this.whiteKeys,
    required this.pressed,
    required this.ripples,
    required this.highlights,
    required this.showLabels,
    required this.blackKeyRect,
  }) : super(repaint: timeSeconds);

  final ValueNotifier<double> timeSeconds;
  final int lowMidi;
  final int highMidi;
  final List<int> whiteKeys;
  final Set<int> pressed;
  final List<({int midi, double startSeconds})> ripples;
  final Map<int, Color> highlights;
  final bool showLabels;
  final Rect Function(int midi, double whiteWidth, double height) blackKeyRect;

  /// 1 right after a key is hit, fading to 0 in 0.6 s.
  double _glowOf(int midi) {
    var glow = pressed.contains(midi) ? 0.85 : 0.0;
    for (final r in ripples) {
      if (r.midi != midi) continue;
      final age = timeSeconds.value - r.startSeconds;
      glow = math.max(glow, 1 - age / 0.6);
    }
    return glow.clamp(0, 1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final whiteWidth = size.width / whiteKeys.length;
    final radius = Radius.circular(math.min(whiteWidth * 0.18, 10));

    for (var i = 0; i < whiteKeys.length; i++) {
      final midi = whiteKeys[i];
      final glow = _glowOf(midi);
      final rect = Rect.fromLTWH(
        i * whiteWidth + 1.5,
        0,
        whiteWidth - 3,
        size.height - (glow > 0 ? 0 : 4),
      );
      var color = const Color(0xFFF7F3FF);
      final highlight = highlights[midi];
      if (highlight != null) color = Color.lerp(color, highlight, 0.75)!;
      color = Color.lerp(color, noteColor(midi), glow * 0.8)!;
      canvas
        ..drawRRect(
          RRect.fromRectAndCorners(
            rect,
            bottomLeft: radius,
            bottomRight: radius,
          ),
          Paint()..color = const Color(0xFF9C93C9),
        )
        ..drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(rect.left, rect.top, rect.width, rect.height - 5),
            bottomLeft: radius,
            bottomRight: radius,
          ),
          Paint()..color = color,
        );
      if (showLabels) {
        _paintLabel(canvas, midi, rect, whiteWidth);
      }
      _paintRipple(canvas, midi, rect);
    }

    for (var midi = lowMidi; midi <= highMidi; midi++) {
      if (!isBlackKey(midi)) continue;
      final glow = _glowOf(midi);
      final rect = blackKeyRect(midi, whiteWidth, size.height);
      var color = const Color(0xFF1B1538);
      final highlight = highlights[midi];
      if (highlight != null) color = Color.lerp(color, highlight, 0.8)!;
      color = Color.lerp(color, noteColor(midi), glow * 0.85)!;
      canvas
        ..drawRRect(
          RRect.fromRectAndCorners(
            rect,
            bottomLeft: radius,
            bottomRight: radius,
          ),
          Paint()..color = const Color(0xFF000000),
        )
        ..drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(
              rect.left,
              rect.top,
              rect.width,
              rect.height - (glow > 0 ? 2 : 6),
            ),
            bottomLeft: radius,
            bottomRight: radius,
          ),
          Paint()..color = color,
        );
      _paintRipple(canvas, midi, rect);
    }
  }

  void _paintRipple(Canvas canvas, int midi, Rect key) {
    for (final r in ripples) {
      if (r.midi != midi) continue;
      final age = timeSeconds.value - r.startSeconds;
      if (age > 0.6) continue;
      final progress = age / 0.6;
      canvas.drawCircle(
        Offset(key.center.dx, key.bottom - key.width * 0.6),
        key.width * (0.3 + progress * 1.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - progress)
          ..color = noteColor(midi).withValues(alpha: 1 - progress),
      );
    }
  }

  void _paintLabel(Canvas canvas, int midi, Rect key, double whiteWidth) {
    final isC = pitchClassOf(midi) == 0;
    final painter = TextPainter(
      text: TextSpan(
        text: isC ? noteName(midi) : pitchClassName(midi),
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: isC ? FontWeight.w900 : FontWeight.w600,
          fontSize: math.min(whiteWidth * 0.3, 13),
          color: isC ? TonicaColors.dusk : const Color(0xFF6A6290),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: whiteWidth);
    painter
      ..paint(
        canvas,
        Offset(
          key.center.dx - painter.width / 2,
          key.bottom - 14 - painter.height,
        ),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_KeyboardPainter old) => true;
}
