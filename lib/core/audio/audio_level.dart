import 'dart:math' as math;
import 'dart:typed_data';

/// Level of a window in dBFS: 0 is full scale, −∞ is digital silence.
/// Clamped at −120 so silence is still a number.
double rmsDb(List<double> samples) {
  if (samples.isEmpty) return -120;
  var sum = 0.0;
  for (final s in samples) {
    sum += s * s;
  }
  final rms = math.sqrt(sum / samples.length);
  if (rms <= 1e-6) return -120;
  return math.max(-120, 20 * math.log(rms) / math.ln10);
}

/// The background noise level from levels measured in a quiet room
/// (RF-02). Uses the 80th percentile, so a cough or a click during
/// calibration does not raise it much. Capped at −40 dBFS: above that
/// the room is too loud and the gate would hide real notes.
double noiseFloorDbFrom(List<double> levelsDb) {
  if (levelsDb.isEmpty) return defaultNoiseFloorDb;
  final sorted = [...levelsDb]..sort();
  final index = ((sorted.length - 1) * 0.8).round();
  return math.min(sorted[index], maxNoiseFloorDb);
}

const double defaultNoiseFloorDb = -60;
const double maxNoiseFloorDb = -40;

/// Signed 16-bit little-endian PCM (what the mic gives) to −1..1 samples.
Float64List pcm16ToSamples(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final samples = Float64List(bytes.length ~/ 2);
  for (var i = 0; i < samples.length; i++) {
    samples[i] = data.getInt16(i * 2, Endian.little) / 32768;
  }
  return samples;
}
