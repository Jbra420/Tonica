import 'package:flutter/widgets.dart';

/// The Tónica palette. A night stage (indigo) lit by warm notes.
///
/// Every screen takes its colors from here or from [noteColor], so the
/// app keeps one look without per-screen hex values.
abstract final class TonicaColors {
  static const Color night = Color(0xFF0E0B2B);
  static const Color dusk = Color(0xFF1D1550);
  static const Color stage = Color(0xFF2A2170);
  static const Color surface = Color(0xFF241C5C);
  static const Color surfaceHigh = Color(0xFF332A80);
  static const Color outline = Color(0x33FFFFFF);

  static const Color text = Color(0xFFF7F3FF);
  static const Color textMuted = Color(0xB3E9E3FF);

  /// Tono's body and the main call to action.
  static const Color amber = Color(0xFFFFC23C);
  static const Color amberDeep = Color(0xFFFF9A1F);
  static const Color blush = Color(0xFFFF8FA3);

  static const Color correct = Color(0xFF3DDC97);
  static const Color wrong = Color(0xFFFF6B6B);
  static const Color listening = Color(0xFF6FD3FF);

  /// Background gradient shared by every screen.
  static const LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [dusk, night],
  );
}

/// The color of a note, from its pitch class: C is red and the wheel
/// turns 30° per semitone up to B (violet). Octaves share a color, so a
/// learner links "this color" with "this note" on every instrument.
Color noteColor(int midi) {
  final pitchClass = midi % 12;
  return HSVColor.fromAHSV(1, pitchClass * 30.0, 0.62, 1).toColor();
}
