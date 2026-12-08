import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:tonica/ui/mascot/mascot_pose.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// Draws Tono on a 100×100 grid scaled to the widget size.
///
/// Reads the pose and the clock through callbacks so that only this
/// painter repaints each frame, never the widget tree above it.
class MascotPainter extends CustomPainter {
  MascotPainter({
    required Listenable repaint,
    required this.readPose,
    required this.readTimeSeconds,
  }) : super(repaint: repaint);

  final MascotPose Function() readPose;
  final double Function() readTimeSeconds;

  static const _ink = Color(0xFF2B1846);
  static const _headCenter = Offset(44, 68);

  @override
  void paint(Canvas canvas, Size size) {
    final pose = readPose();
    final t = readTimeSeconds();
    final unit = size.shortestSide / 100;
    canvas
      ..save()
      ..scale(unit);

    final hopHeight =
        pose.hopAmount * 14 * math.sin(t * math.pi * pose.hopsPerSecond).abs();
    final breathing = 1 + 0.022 * math.sin(t * 2.4);

    _paintShadow(canvas, hopHeight);
    _paintSoundRings(canvas, pose, t);

    canvas
      ..save()
      ..translate(_headCenter.dx, 92 - hopHeight)
      ..rotate(pose.leanRadians)
      ..scale(1 + 0.08 * pose.squash, (1 - 0.12 * pose.squash) * breathing)
      ..translate(-_headCenter.dx, -92);
    _paintStemAndFlag(canvas, pose, t);
    _paintHead(canvas);
    _paintFace(canvas, pose, t);
    canvas.restore();

    _paintSparkles(canvas, pose, t);
    canvas.restore();
  }

  void _paintShadow(Canvas canvas, double hopHeight) {
    final shrink = 1 - hopHeight / 30;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(46, 95),
        width: 54 * shrink,
        height: 7 * shrink,
      ),
      Paint()..color = const Color(0x55000000),
    );
  }

  void _paintStemAndFlag(Canvas canvas, MascotPose pose, double t) {
    const stemX = 69.0;
    const stemTop = 14.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(stemX - 3.2, stemTop, stemX + 3.2, 66),
        const Radius.circular(3.2),
      ),
      Paint()..color = TonicaColors.amberDeep,
    );

    // The flag hangs from the stem top. Lift raises its tip; the wave
    // swings its middle, like hair in the wind.
    final wave = math.sin(t * 2 * math.pi * pose.flagWavesPerSecond) * 4;
    final tipY = 40 - pose.flagLift * 14;
    final flag = Path()
      ..moveTo(stemX, stemTop)
      ..cubicTo(
        stemX + 16,
        stemTop + 4 + wave,
        stemX + 24,
        tipY - 10,
        stemX + 14 + wave / 2,
        tipY,
      )
      ..cubicTo(
        stemX + 16,
        tipY - 12,
        stemX + 8,
        stemTop + 14,
        stemX,
        stemTop + 12,
      )
      ..close();
    canvas.drawPath(flag, Paint()..color = TonicaColors.amberDeep);
  }

  void _paintHead(Canvas canvas) {
    final head = Rect.fromCenter(center: _headCenter, width: 62, height: 48);
    canvas
      ..save()
      ..translate(_headCenter.dx, _headCenter.dy)
      ..rotate(-0.32)
      ..translate(-_headCenter.dx, -_headCenter.dy)
      ..drawOval(
        head,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.4, -0.5),
            radius: 0.95,
            colors: [
              Color(0xFFFFE08A),
              TonicaColors.amber,
              TonicaColors.amberDeep,
            ],
            stops: [0, 0.45, 1],
          ).createShader(head),
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(27, 57), width: 12, height: 6),
        Paint()..color = const Color(0x66FFFFFF),
      )
      ..restore();
  }

  void _paintFace(Canvas canvas, MascotPose pose, double t) {
    final eyeHeight = 8.5 * pose.eyeOpen * blinkFactorAt(t);
    final pupilShift = Offset(pose.gaze.dx * 2.4, pose.gaze.dy * 2.4);
    for (final eye in const [Offset(34, 66), Offset(53, 62)]) {
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: 11, height: math.max(eyeHeight, 1)),
        Paint()..color = const Color(0xFFFFFFFF),
      );
      if (eyeHeight > 2) {
        canvas
          ..drawCircle(eye + pupilShift, 3.4, Paint()..color = _ink)
          ..drawCircle(
            eye + pupilShift + const Offset(-1.1, -1.3),
            1.1,
            Paint()..color = const Color(0xFFFFFFFF),
          );
      }
    }

    final blush = Paint()..color = TonicaColors.blush.withValues(alpha: 0.55);
    canvas
      ..drawCircle(const Offset(26, 74), 4.2, blush)
      ..drawCircle(const Offset(60, 70), 4.2, blush);

    const left = Offset(37, 76);
    const right = Offset(52, 73);
    final upperBend = pose.smile * 2.5;
    final lowerBend = pose.smile * 6 + pose.mouthOpen * 7;
    final mouth = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(44.5, 74.5 + upperBend, right.dx, right.dy);
    if (pose.mouthOpen > 0.05) {
      mouth
        ..quadraticBezierTo(44.5, 74.5 + lowerBend, left.dx, left.dy)
        ..close();
      canvas.drawPath(mouth, Paint()..color = _ink);
    } else {
      final smileOnly = Path()
        ..moveTo(left.dx, left.dy)
        ..quadraticBezierTo(44.5, 74.5 + pose.smile * 7, right.dx, right.dy);
      canvas.drawPath(
        smileOnly,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintSoundRings(Canvas canvas, MascotPose pose, double t) {
    if (pose.soundRings < 0.02) return;
    for (var i = 0; i < 3; i++) {
      final phase = (t * 0.9 + i / 3) % 1;
      final radius = 6 + phase * 18;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(8, 62), radius: radius),
        -0.7,
        1.4,
        false,
        Paint()
          ..color = TonicaColors.listening.withValues(
            alpha: pose.soundRings * (1 - phase),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintSparkles(Canvas canvas, MascotPose pose, double t) {
    if (pose.sparkle < 0.02) return;
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3 + t * 0.8;
      final twinkle = (math.sin(t * 6 + i * 1.7) + 1) / 2;
      final center =
          const Offset(46, 54) +
          Offset(math.cos(angle) * 44, math.sin(angle) * 38);
      _paintStar(
        canvas,
        center,
        2.5 + 2.5 * twinkle,
        noteColor(60 + i * 2).withValues(alpha: pose.sparkle * twinkle),
      );
    }
  }

  void _paintStar(Canvas canvas, Offset center, double radius, Color color) {
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : radius * 0.35;
      final angle = i * math.pi / 4;
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(star..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(MascotPainter oldDelegate) => false;
}
