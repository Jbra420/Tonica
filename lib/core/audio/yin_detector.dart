import 'dart:typed_data';

/// A detected pitch: frequency and how sure the detector is (0–1).
typedef PitchEstimate = ({double frequencyHz, double confidence});

/// Detects the fundamental frequency of one window of samples with the
/// YIN algorithm (de Cheveigné & Kawahara, 2002).
///
/// [samples] are mono values in −1..1. Returns null when the window has
/// no clear pitch (silence, noise, a chord). Pure Dart: tested with the
/// `.wav` files in `fixtures/audio/`, no phone needed.
///
/// The window must hold at least two periods of [minFrequencyHz]: at
/// 44.1 kHz and 60 Hz that is 1470 samples, so use 2048.
PitchEstimate? detectPitchYin(
  List<double> samples,
  double sampleRateHz, {
  double threshold = 0.12,
  double minFrequencyHz = 60,
  double maxFrequencyHz = 1600,
}) {
  final minLag = (sampleRateHz / maxFrequencyHz).floor().clamp(2, 1 << 20);
  final maxLag = (sampleRateHz / minFrequencyHz).ceil();
  final windowSize = samples.length - maxLag;
  if (windowSize < maxLag) {
    throw ArgumentError(
      'Need at least ${2 * maxLag} samples for ${minFrequencyHz}Hz, '
      'got ${samples.length}',
    );
  }

  // Steps 1–4 in one pass, so high notes stop early:
  // 1–2. difference d(lag) = Σ (x[i] − x[i + lag])²;
  // 3. cumulative mean normalized difference d'(lag), which removes the
  //    bias toward small lags so d'(lag) is low only at real periods;
  // 4. the first dip under the threshold, followed down to its bottom.
  //    Taking the first dip (not the global minimum) avoids octave
  //    errors, where two periods look as good as one.
  final normalized = Float64List(maxLag + 2)..[0] = 1;
  var runningSum = 0.0;
  var bestLag = -1;
  for (var lag = 1; lag <= maxLag; lag++) {
    var difference = 0.0;
    for (var i = 0; i < windowSize; i++) {
      final delta = samples[i] - samples[i + lag];
      difference += delta * delta;
    }
    runningSum += difference;
    normalized[lag] = runningSum == 0 ? 1 : difference * lag / runningSum;

    if (bestLag < 0) {
      if (lag >= minLag && normalized[lag] < threshold) bestLag = lag;
    } else if (normalized[lag] < normalized[bestLag]) {
      bestLag = lag;
    } else {
      break; // Past the bottom of the dip; lag + 1 is now known.
    }
  }
  if (bestLag < 0) return null;

  // Step 5: parabolic interpolation between neighbouring lags gives
  // sub-sample precision (needed for ±5 cents at high notes).
  var refinedLag = bestLag.toDouble();
  if (bestLag > minLag && bestLag < maxLag) {
    final before = normalized[bestLag - 1];
    final at = normalized[bestLag];
    final after = normalized[bestLag + 1];
    final curvature = before - 2 * at + after;
    if (curvature != 0) refinedLag += 0.5 * (before - after) / curvature;
  }

  return (
    frequencyHz: sampleRateHz / refinedLag,
    confidence: (1 - normalized[bestLag]).clamp(0, 1).toDouble(),
  );
}
