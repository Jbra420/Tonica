import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:tonica/core/music/guitar_tuning.dart';
import 'package:tonica/core/music/pitch.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// A dot drawn on the neck: where to play, or what was played.
class FretMark {
  const FretMark({required this.position, required this.color, this.label});

  final FretPosition position;
  final Color color;
  final String? label;
}

/// The guitar neck seen from the player, low E string at the bottom.
///
/// Shared by the tuner (string guide, no frets) and the games (where to
/// play). [vibratingString] shakes one string with [vibration] (0–1),
/// e.g. the mic level, so the neck reacts to the real instrument.
class FretboardView extends StatefulWidget {
  const FretboardView({
    this.fretCount = 5,
    this.marks = const [],
    this.highlightedString,
    this.vibratingString,
    this.vibration = 0,
    this.tuningMidi = standardGuitarTuningMidi,
    super.key,
  });

  /// 0 shows only the open strings with their names (tuner guide).
  final int fretCount;
  final List<FretMark> marks;

  /// String number (6 = low E) drawn brighter.
  final int? highlightedString;
  final int? vibratingString;
  final double vibration;
  final List<int> tuningMidi;

  @override
  State<FretboardView> createState() => _FretboardViewState();
}

class _FretboardViewState extends State<FretboardView>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _timeSeconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _timeSeconds.value = elapsed.inMicroseconds / 1e6,
  );

  @override
  void didUpdateWidget(FretboardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  // Only animate while a string is shaking.
  void _syncTicker() {
    final isShaking = widget.vibratingString != null && widget.vibration > 0;
    if (isShaking && !_ticker.isActive) _ticker.start().ignore();
    if (!isShaking && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _timeSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.tuningMidi.length;
    final semantics = [
      for (final m in widget.marks)
        '${m.position.stringNumber}/${m.position.fret}',
    ].join(', ');
    return Semantics(
      label: semantics,
      child: AspectRatio(
        aspectRatio: widget.fretCount == 0 ? 2.2 : 0.9 + widget.fretCount * 0.5,
        child: CustomPaint(
          painter: _FretboardPainter(
            timeSeconds: _timeSeconds,
            fretCount: widget.fretCount,
            marks: widget.marks,
            highlightedString: widget.highlightedString,
            vibratingString: widget.vibratingString,
            vibration: widget.vibration,
            tuningMidi: widget.tuningMidi,
            stringCount: strings,
          ),
        ),
      ),
    );
  }
}

class _FretboardPainter extends CustomPainter {
  _FretboardPainter({
    required this.timeSeconds,
    required this.fretCount,
    required this.marks,
    required this.highlightedString,
    required this.vibratingString,
    required this.vibration,
    required this.tuningMidi,
    required this.stringCount,
  }) : super(repaint: timeSeconds);

  final ValueNotifier<double> timeSeconds;
  final int fretCount;
  final List<FretMark> marks;
  final int? highlightedString;
  final int? vibratingString;
  final double vibration;
  final List<int> tuningMidi;
  final int stringCount;

  static const _labelWidth = 44.0;
  static const _inlayFrets = {3, 5, 7, 9, 12};

  @override
  void paint(Canvas canvas, Size size) {
    final neck = Rect.fromLTRB(_labelWidth, 8, size.width - 8, size.height - 8);
    final stringGap = neck.height / (stringCount - 1);
    final fretWidth = fretCount == 0 ? neck.width : neck.width / fretCount;

    // Y of a string: 1st string (high E) on top, 6th at the bottom.
    double stringY(int stringNumber) =>
        neck.top + (stringNumber - 1) * stringGap;

    canvas.drawRRect(
      RRect.fromRectAndRadius(neck.inflate(6), const Radius.circular(12)),
      Paint()..color = const Color(0xFF3A2414),
    );

    if (fretCount > 0) {
      final inlay = Paint()..color = const Color(0x33FFFFFF);
      for (var fret = 1; fret <= fretCount; fret++) {
        final x = neck.left + fret * fretWidth;
        canvas.drawLine(
          Offset(x, neck.top - 4),
          Offset(x, neck.bottom + 4),
          Paint()
            ..color = const Color(0xFFB8B0A0)
            ..strokeWidth = 2,
        );
        if (_inlayFrets.contains(fret)) {
          canvas.drawCircle(
            Offset(x - fretWidth / 2, neck.center.dy),
            stringGap * 0.18,
            inlay,
          );
        }
      }
      // The nut.
      canvas.drawRect(
        Rect.fromLTWH(neck.left - 3, neck.top - 6, 6, neck.height + 12),
        Paint()..color = const Color(0xFFF1E9D2),
      );
    }

    final t = timeSeconds.value;
    for (var n = 1; n <= stringCount; n++) {
      final y = stringY(n);
      final isHighlighted = n == highlightedString;
      final openMidi = tuningMidi[stringCount - n];
      final thickness = 1.2 + (n - 1) * 0.45;
      final paint = Paint()
        ..color = isHighlighted
            ? noteColor(openMidi)
            : const Color(0xFFD8D2C4).withValues(alpha: 0.8)
        ..strokeWidth = isHighlighted ? thickness + 1.5 : thickness
        ..style = PaintingStyle.stroke;
      if (n == vibratingString && vibration > 0) {
        final path = Path()..moveTo(neck.left, y);
        const segments = 48;
        for (var i = 1; i <= segments; i++) {
          final x = neck.left + neck.width * i / segments;
          // A standing wave: still at both ends, widest in the middle.
          final envelope = math.sin(math.pi * i / segments);
          final shake = math.sin(t * 70 + i * 0.4);
          path.lineTo(x, y + envelope * shake * vibration * stringGap * 0.3);
        }
        canvas.drawPath(path, paint);
      } else {
        canvas.drawLine(Offset(neck.left, y), Offset(neck.right, y), paint);
      }
      _paintText(
        canvas,
        pitchClassName(openMidi),
        Offset(_labelWidth / 2 - 4, y),
        isHighlighted ? noteColor(openMidi) : TonicaColors.textMuted,
        isHighlighted ? 15 : 13,
      );
    }

    for (final mark in marks) {
      final fret = mark.position.fret;
      final x = fret == 0 || fretCount == 0
          ? neck.left - 14
          : neck.left + (fret - 0.5) * fretWidth;
      final center = Offset(x, stringY(mark.position.stringNumber));
      final radius = math.min(stringGap * 0.42, 16).toDouble();
      canvas
        ..drawCircle(
          center,
          radius + 4,
          Paint()..color = mark.color.withValues(alpha: 0.35),
        )
        ..drawCircle(center, radius, Paint()..color = mark.color);
      if (mark.label != null) {
        _paintText(canvas, mark.label!, center, TonicaColors.night, 11);
      }
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
    double fontSize,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: fontSize,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_FretboardPainter old) =>
      old.fretCount != fretCount ||
      old.marks != marks ||
      old.highlightedString != highlightedString ||
      old.vibratingString != vibratingString ||
      old.vibration != vibration;
}
