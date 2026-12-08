import 'dart:math' as math;
import 'dart:ui' show Offset, lerpDouble;

/// What Tono is feeling. Screens pick one; the painter does the rest.
enum MascotMood { idle, listening, happy, sad, celebrate, thinking }

/// The numbers that describe one facial expression and body posture.
/// Moods are just presets, and [lerp] blends any two of them.
class MascotPose {
  const MascotPose({
    this.hopAmount = 0,
    this.hopsPerSecond = 2,
    this.eyeOpen = 1,
    this.smile = 0.4,
    this.mouthOpen = 0,
    this.flagLift = 0,
    this.flagWavesPerSecond = 0.6,
    this.gaze = Offset.zero,
    this.leanRadians = 0,
    this.squash = 0,
    this.sparkle = 0,
    this.soundRings = 0,
  });

  factory MascotPose.forMood(MascotMood mood) => switch (mood) {
    MascotMood.idle => const MascotPose(),
    MascotMood.listening => const MascotPose(
      eyeOpen: 1.15,
      smile: 0.15,
      mouthOpen: 0.25,
      flagLift: 0.5,
      flagWavesPerSecond: 1.6,
      gaze: Offset(-0.7, 0),
      leanRadians: -0.08,
      soundRings: 1,
    ),
    MascotMood.happy => const MascotPose(
      hopAmount: 0.6,
      hopsPerSecond: 2.2,
      eyeOpen: 0.55,
      smile: 1,
      mouthOpen: 0.7,
      flagLift: 1,
      flagWavesPerSecond: 2.4,
    ),
    MascotMood.sad => const MascotPose(
      eyeOpen: 0.6,
      smile: -0.8,
      flagLift: -1,
      flagWavesPerSecond: 0.3,
      gaze: Offset(0, 0.6),
      leanRadians: 0.06,
      squash: 1,
    ),
    MascotMood.celebrate => const MascotPose(
      hopAmount: 1,
      hopsPerSecond: 2.8,
      eyeOpen: 0.4,
      smile: 1,
      mouthOpen: 1,
      flagLift: 1,
      flagWavesPerSecond: 3.2,
      sparkle: 1,
    ),
    MascotMood.thinking => const MascotPose(
      smile: 0,
      flagLift: 0.2,
      flagWavesPerSecond: 0.4,
      gaze: Offset(0.6, -0.8),
      leanRadians: 0.05,
    ),
  };

  /// 0 = still, 1 = big jumps.
  final double hopAmount;
  final double hopsPerSecond;

  /// 0 = closed, 1 = normal, above 1 = surprised.
  final double eyeOpen;

  /// -1 = frown, 0 = flat, 1 = big smile.
  final double smile;

  /// 0 = closed mouth, 1 = wide open.
  final double mouthOpen;

  /// -1 = drooping flag, 1 = flag up high.
  final double flagLift;
  final double flagWavesPerSecond;

  /// Where the pupils look, each axis in -1..1.
  final Offset gaze;
  final double leanRadians;

  /// 0 = normal, 1 = squashed down (sad).
  final double squash;

  /// 0..1 opacity of the stars around Tono.
  final double sparkle;

  /// 0..1 opacity of the sound waves next to Tono.
  final double soundRings;

  // Flutter convention: `lerp` is a static method (like `Color.lerp`).
  // ignore: prefer_constructors_over_static_methods
  static MascotPose lerp(MascotPose a, MascotPose b, double t) {
    double mix(double x, double y) => lerpDouble(x, y, t)!;
    return MascotPose(
      hopAmount: mix(a.hopAmount, b.hopAmount).clamp(0, 1.2),
      hopsPerSecond: mix(a.hopsPerSecond, b.hopsPerSecond),
      eyeOpen: mix(a.eyeOpen, b.eyeOpen).clamp(0.1, 1.3),
      smile: mix(a.smile, b.smile).clamp(-1.2, 1.2),
      mouthOpen: mix(a.mouthOpen, b.mouthOpen).clamp(0, 1.2),
      flagLift: mix(a.flagLift, b.flagLift),
      flagWavesPerSecond: mix(a.flagWavesPerSecond, b.flagWavesPerSecond),
      gaze: Offset.lerp(a.gaze, b.gaze, t)!,
      leanRadians: mix(a.leanRadians, b.leanRadians),
      squash: mix(a.squash, b.squash).clamp(0, 1.2),
      sparkle: mix(a.sparkle, b.sparkle).clamp(0, 1),
      soundRings: mix(a.soundRings, b.soundRings).clamp(0, 1),
    );
  }
}

/// How open the eyes are at [timeSeconds] (blinks
/// every 3.7 s for about 0.14 s).
double blinkFactorAt(double timeSeconds) {
  const periodSeconds = 3.7;
  const blinkSeconds = 0.14;
  final phase = timeSeconds % periodSeconds;
  if (phase > blinkSeconds) return 1;
  return (math.cos(phase / blinkSeconds * 2 * math.pi) + 1) / 2;
}
