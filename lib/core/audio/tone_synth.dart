import 'dart:math' as math;
import 'dart:typed_data';

import 'package:tonica/core/music/pitch.dart';

/// Which simple synthetic voice to render. No samples: everything is
/// computed, so the app stays small and works offline.
enum ToneTimbre {
  /// Plucked string (Karplus–Strong): bright attack, natural decay.
  guitar,

  /// Struck string: a few harmonics, the high ones fading faster.
  piano,
}

/// Renders one note as mono samples in −1..1.
///
/// Pure and deterministic ([seed] fixes the pluck noise), so tests can
/// check its pitch with the same YIN detector the mic uses.
Float64List renderTone(
  int midi, {
  required ToneTimbre timbre,
  int sampleRateHz = 44100,
  int durationMs = 1200,
  int seed = 7,
}) {
  final length = sampleRateHz * durationMs ~/ 1000;
  final frequencyHz = midiToFrequencyHz(midi);
  final samples = switch (timbre) {
    ToneTimbre.guitar => _karplusStrong(
      frequencyHz,
      sampleRateHz,
      length,
      seed,
    ),
    ToneTimbre.piano => _additivePiano(frequencyHz, sampleRateHz, length),
  };
  // Short fade in and out avoid clicks.
  final fadeIn = sampleRateHz ~/ 400;
  final fadeOut = sampleRateHz ~/ 40;
  for (var i = 0; i < fadeIn && i < length; i++) {
    samples[i] *= i / fadeIn;
  }
  for (var i = 0; i < fadeOut && i < length; i++) {
    samples[length - 1 - i] *= i / fadeOut;
  }
  return samples;
}

/// A burst of noise in a delay line one period long, averaged on every
/// pass: the average is a low-pass filter, so high harmonics die first,
/// just like a real string.
Float64List _karplusStrong(
  double frequencyHz,
  int sampleRateHz,
  int length,
  int seed,
) {
  final random = math.Random(seed);
  final exactPeriod = sampleRateHz / frequencyHz;
  final period = exactPeriod.floor();
  // Averaging a sample with the next one delays the loop by period − 0.5;
  // an all-pass filter adds the missing fraction so the pitch is exact.
  final fraction = exactPeriod - period + 0.5;
  final allPass = (1 - fraction) / (1 + fraction);
  final line = Float64List.fromList([
    for (var i = 0; i < period; i++) random.nextDouble() * 2 - 1,
  ]);
  final out = Float64List(length);
  var previousIn = 0.0;
  var previousOut = 0.0;
  for (var i = 0; i < length; i++) {
    final index = i % period;
    final current = line[index];
    final next = line[(index + 1) % period];
    final averaged = 0.4985 * (current + next);
    final tuned = allPass * averaged + previousIn - allPass * previousOut;
    previousIn = averaged;
    previousOut = tuned;
    line[index] = tuned;
    out[i] = current * 0.6;
  }
  return out;
}

Float64List _additivePiano(double frequencyHz, int sampleRateHz, int length) {
  const harmonicLevels = [1.0, 0.55, 0.3, 0.2, 0.12, 0.08];
  final out = Float64List(length);
  for (var h = 0; h < harmonicLevels.length; h++) {
    final harmonicHz = frequencyHz * (h + 1);
    if (harmonicHz > sampleRateHz / 2) break;
    final step = 2 * math.pi * harmonicHz / sampleRateHz;
    final decayPerSample = (2.2 + h * 1.4) / sampleRateHz;
    for (var i = 0; i < length; i++) {
      out[i] +=
          harmonicLevels[h] *
          math.sin(step * i) *
          math.exp(-decayPerSample * i);
    }
  }
  for (var i = 0; i < length; i++) {
    out[i] *= 0.32;
  }
  return out;
}

/// Wraps samples in a 16-bit mono WAV file (what the audio engine loads).
Uint8List encodeWav16(Float64List samples, int sampleRateHz) {
  final dataBytes = samples.length * 2;
  final bytes = ByteData(44 + dataBytes);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataBytes, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, sampleRateHz, Endian.little)
    ..setUint32(28, sampleRateHz * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, dataBytes, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final value = (samples[i].clamp(-1, 1) * 32767).round();
    bytes.setInt16(44 + i * 2, value, Endian.little);
  }
  return bytes.buffer.asUint8List();
}
