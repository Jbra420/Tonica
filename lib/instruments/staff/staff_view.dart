import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/music/staff.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// A treble-clef staff with one note (RF-15), drawn with `CustomPainter`.
///
/// [noteX] places the note from 0 (just after the clef) to 1 (the right
/// edge): the reading game moves it toward the clef as time runs out.
class StaffView extends StatelessWidget {
  const StaffView({
    required this.midi,
    required this.noteX,
    required this.noteColor,
    this.isNoteVisible = true,
    super.key,
  });

  final int midi;
  final double noteX;
  final Color noteColor;
  final bool isNoteVisible;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StaffPainter(
        position: staffPositionOf(midi),
        noteX: noteX,
        noteColor: noteColor,
        isNoteVisible: isNoteVisible,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _StaffPainter extends CustomPainter {
  _StaffPainter({
    required this.position,
    required this.noteX,
    required this.noteColor,
    required this.isNoteVisible,
  });

  final StaffPosition position;
  final double noteX;
  final Color noteColor;
  final bool isNoteVisible;

  @override
  void paint(Canvas canvas, Size size) {
    // Room for 3 ledger lines above and below: 8 + 2×6 steps tall.
    final gap = size.height / 11; // between two lines
    final half = gap / 2; // one step (line ↔ space)
    final bottomY = size.height / 2 + 2 * gap;
    double yOf(int step) => bottomY - step * half;
    final line = Paint()
      ..color = TonicaColors.textMuted
      ..strokeWidth = 1.6;
    const left = 8.0;
    final right = size.width - 8;
    for (var s = 0; s <= staffTopStep; s += 2) {
      canvas.drawLine(Offset(left, yOf(s)), Offset(right, yOf(s)), line);
    }
    final clefWidth = gap * 2.6;
    _drawClef(canvas, Offset(left + gap * 1.3, yOf(2)), gap);
    if (!isNoteVisible) return;

    final startX = left + clefWidth + gap * 1.5;
    final x = startX + (right - gap * 1.5 - startX) * noteX.clamp(0, 1);
    final y = yOf(position.step);
    for (final s in ledgerStepsFor(position.step)) {
      canvas.drawLine(
        Offset(x - gap * 0.95, yOf(s)),
        Offset(x + gap * 0.95, yOf(s)),
        line,
      );
    }
    // A tilted oval note head with a glow, and its stem.
    final glow = Paint()
      ..color = noteColor.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas
      ..drawCircle(Offset(x, y), gap * 0.9, glow)
      ..save()
      ..translate(x, y)
      ..rotate(-0.35)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: gap * 1.35, height: gap),
        Paint()..color = noteColor,
      )
      ..restore();
    // Stem up below the middle line, down from it and above.
    final isStemUp = position.step < 4;
    final stemX = isStemUp ? x + gap * 0.62 : x - gap * 0.62;
    canvas.drawLine(
      Offset(stemX, y),
      Offset(stemX, isStemUp ? y - gap * 3.4 : y + gap * 3.4),
      Paint()
        ..color = noteColor
        ..strokeWidth = 2.4,
    );
    if (position.isSharp) {
      final sharp = TextPainter(
        text: TextSpan(
          text: '♯',
          style: TextStyle(color: noteColor, fontSize: gap * 2),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      sharp.paint(
        canvas,
        Offset(x - gap * 1.4 - sharp.width, y - sharp.height / 2),
      );
    }
  }

  /// A hand-drawn G clef whose curl wraps the G line at [gLine]; one
  /// unit is the [gap] between two staff lines (y grows downward).
  void _drawClef(Canvas canvas, Offset gLine, double gap) {
    final path = Path();
    void moveTo(double x, double y) =>
        path.moveTo(gLine.dx + x * gap, gLine.dy + y * gap);
    void lineTo(double x, double y) =>
        path.lineTo(gLine.dx + x * gap, gLine.dy + y * gap);
    void curve(List<double> c) => path.cubicTo(
      gLine.dx + c[0] * gap,
      gLine.dy + c[1] * gap,
      gLine.dx + c[2] * gap,
      gLine.dy + c[3] * gap,
      gLine.dx + c[4] * gap,
      gLine.dy + c[5] * gap,
    );
    // Curl around the G line and the belly…
    moveTo(0.15, 0.1);
    curve([-0.45, 0, -0.3, -0.75, 0.25, -0.7]);
    curve([0.95, -0.6, 0.95, 0.75, 0.1, 0.8]);
    curve([-0.9, 0.85, -1, -0.4, -0.3, -1.3]);
    // …up to the top loop…
    curve([0.3, -2, 0.7, -2.8, 0.45, -3.4]);
    curve([0.2, -3.9, -0.25, -3.1, -0.15, -2.4]);
    // …and the long stroke down, ending in a dot below the staff.
    lineTo(0.35, 1.9);
    curve([0.45, 2.5, -0.1, 2.7, -0.35, 2.4]);
    final ink = Paint()..color = TonicaColors.text;
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = gap * 0.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = TonicaColors.text,
      )
      ..drawCircle(
        Offset(gLine.dx - 0.3 * gap, gLine.dy + 2.3 * gap),
        gap * 0.22,
        ink,
      );
  }

  @override
  bool shouldRepaint(_StaffPainter old) =>
      old.noteX != noteX ||
      old.position != position ||
      old.noteColor != noteColor ||
      old.isNoteVisible != isNoteVisible;
}
