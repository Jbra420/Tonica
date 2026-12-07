import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/audio/audio_level.dart';
import 'package:tonica/core/audio/latency_log.dart';
import 'package:tonica/core/audio/note_onset_detector.dart';
import 'package:tonica/core/audio/pitch_tracker.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/music/pitch.dart';

const sampleRateHz = 44100.0;

List<double> sine(int midi, int length, {double amplitude = 0.4}) => [
  for (var i = 0; i < length; i++)
    amplitude *
        math.sin(2 * math.pi * midiToFrequencyHz(midi) * i / sampleRateHz),
];

List<PitchReading> track(List<double> samples, {double noiseFloorDb = -60}) {
  final tracker = PitchTracker(
    sampleRateHz: sampleRateHz,
    noiseFloorDb: noiseFloorDb,
  );
  final readings = <PitchReading>[];
  for (var start = 0; start < samples.length; start += 512) {
    final end = math.min(start + 512, samples.length);
    readings.addAll(
      tracker.addSamples(
        samples.sublist(start, end),
        (end * 1000 / sampleRateHz).round(),
      ),
    );
  }
  return readings;
}

void main() {
  group('audio level', () {
    test('rmsDb of full-scale sine is about −3 dB; silence is −120', () {
      expect(rmsDb(sine(69, 4410, amplitude: 1)), closeTo(-3.01, 0.05));
      expect(rmsDb(List.filled(100, 0)), -120);
    });

    test('noise floor ignores spikes and is capped', () {
      expect(noiseFloorDbFrom([-70, -68, -69, -71, -20]), -68);
      expect(noiseFloorDbFrom([-30, -31]), maxNoiseFloorDb);
      expect(noiseFloorDbFrom([]), defaultNoiseFloorDb);
    });

    test('pcm16 bytes become samples in −1..1', () {
      final bytes = Uint8List.fromList([0x00, 0x80, 0xFF, 0x7F, 0, 0]);
      expect(pcm16ToSamples(bytes), [-1, 32767 / 32768, 0]);
    });
  });

  group('PitchTracker', () {
    test('one reading per hop once the first window is full', () {
      final readings = track(sine(57, 2048 + 1024 * 4));
      expect(readings, hasLength(5));
      expect(readings.every((r) => r.note?.midi == 57), isTrue);
    });

    test('quiet sound under the gate has a level but no pitch', () {
      final readings = track(
        sine(57, 4096, amplitude: 0.001),
        noiseFloorDb: -50,
      );
      expect(readings.every((r) => !r.hasPitch), isTrue);
    });

    test('timestamps step by the hop duration', () {
      final readings = track(sine(57, 2048 + 1024 * 2));
      expect(readings[1].timestampMs - readings[0].timestampMs, closeTo(23, 1));
    });
  });

  group('NoteOnsetDetector', () {
    PitchReading at(int? midi, int timeMs, {double cents = 0}) => PitchReading(
      levelDb: -20,
      timestampMs: timeMs,
      frequencyHz: midi == null ? null : midiToFrequencyHz(midi + cents / 100),
      confidence: midi == null ? 0 : 0.9,
    );

    test('publishes once per note, after two stable readings', () {
      final detector = NoteOnsetDetector();
      final events = [
        for (final r in [
          at(60, 0, cents: 4),
          at(60, 23, cents: 6),
          at(60, 46),
          at(60, 69),
        ])
          detector.addReading(r),
      ].whereType<NoteEvent>().toList();
      expect(events, hasLength(1));
      expect(events.single.midi, 60);
      expect(events.single.offsetCents, closeTo(5, 1e-6));
      expect(events.single.source, NoteSource.mic);
      expect(events.single.timestampMs, 0);
    });

    test('a new note, or the same note after silence, publishes again', () {
      final detector = NoteOnsetDetector();
      final midis = [
        for (final r in [
          at(60, 0),
          at(60, 1),
          at(62, 2),
          at(62, 3),
          at(null, 4),
          at(62, 5),
          at(62, 6),
        ])
          detector.addReading(r)?.midi,
      ].whereType<int>().toList();
      expect(midis, [60, 62, 62]);
    });

    test('a one-reading glitch is ignored', () {
      final detector = NoteOnsetDetector();
      final midis = [
        for (final r in [at(60, 0), at(60, 1), at(72, 2), at(60, 3)])
          detector.addReading(r)?.midi,
      ].whereType<int>().toList();
      expect(midis, [60]);
    });
  });

  test('LatencyLog keeps the last values and the 95th percentile', () {
    final log = LatencyLog(capacity: 3);
    expect(log.averageMs, isNull);
    [100, 10, 20, 30].forEach(log.record);
    expect(log.count, 3);
    expect(log.lastMs, 30);
    expect(log.averageMs, 20);
    expect(log.p95Ms, 30);
  });
}
