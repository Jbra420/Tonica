import 'dart:typed_data';

import 'package:tonica/core/audio/audio_level.dart';
import 'package:tonica/core/audio/yin_detector.dart';
import 'package:tonica/core/music/pitch.dart';

/// What the mic hears in one window: a level always, a pitch only when
/// the sound is loud and clear enough.
class PitchReading {
  const PitchReading({
    required this.levelDb,
    required this.timestampMs,
    this.frequencyHz,
    this.confidence = 0,
  });

  final double levelDb;
  final double? frequencyHz;
  final double confidence;

  /// When the last sample of the window was captured.
  final int timestampMs;

  bool get hasPitch => frequencyHz != null;

  /// Nearest note and its deviation; null without pitch.
  ({int midi, double offsetCents})? get note =>
      hasPitch ? nearestNote(frequencyHz!) : null;
}

/// Cuts the mic stream into overlapping windows and reads each one.
///
/// Windows of [windowSize] samples every [hopSize] samples: at 44.1 kHz,
/// 2048/1024 means a reading every 23 ms that still catches a low E2.
/// A pitch is kept only if the level is [gateDb] above the noise floor
/// and YIN is at least [minConfidence] sure.
class PitchTracker {
  PitchTracker({
    required this.sampleRateHz,
    this.noiseFloorDb = defaultNoiseFloorDb,
    this.windowSize = 2048,
    this.hopSize = 1024,
    this.gateDb = 10,
    this.minConfidence = 0.85,
  }) : _window = Float64List(windowSize);

  final double sampleRateHz;
  double noiseFloorDb;
  final int windowSize;
  final int hopSize;
  final double gateDb;
  final double minConfidence;

  final Float64List _window;
  int _filled = 0;

  /// Adds a chunk of samples captured ending at [timestampMs] and returns
  /// one reading per window completed by it (often 0 or 1).
  List<PitchReading> addSamples(List<double> chunk, int timestampMs) {
    final readings = <PitchReading>[];
    for (var i = 0; i < chunk.length; i++) {
      _window[_filled++] = chunk[i];
      if (_filled == windowSize) {
        // Time of this sample: chunk end minus the samples still after it.
        final samplesAfter = chunk.length - 1 - i;
        final atMs = timestampMs - (samplesAfter * 1000 / sampleRateHz).round();
        readings.add(_read(atMs));
        // Keep the last (windowSize − hopSize) samples for the overlap.
        _window.setRange(0, windowSize - hopSize, _window, hopSize);
        _filled = windowSize - hopSize;
      }
    }
    return readings;
  }

  PitchReading _read(int timestampMs) {
    final levelDb = rmsDb(_window);
    if (levelDb < noiseFloorDb + gateDb) {
      return PitchReading(levelDb: levelDb, timestampMs: timestampMs);
    }
    final estimate = detectPitchYin(_window, sampleRateHz);
    if (estimate == null || estimate.confidence < minConfidence) {
      return PitchReading(levelDb: levelDb, timestampMs: timestampMs);
    }
    return PitchReading(
      levelDb: levelDb,
      timestampMs: timestampMs,
      frequencyHz: estimate.frequencyHz,
      confidence: estimate.confidence,
    );
  }

  void reset() => _filled = 0;
}
