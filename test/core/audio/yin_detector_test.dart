import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/audio/yin_detector.dart';
import 'package:tonica/core/music/pitch.dart';

List<double> tone(
  double frequencyHz, {
  double sampleRateHz = 44100,
  int length = 2048,
  int harmonics = 1,
}) => [
  for (var i = 0; i < length; i++)
    [
          for (var h = 1; h <= harmonics; h++)
            math.sin(2 * math.pi * frequencyHz * h * i / sampleRateHz) / h,
        ].reduce((a, b) => a + b) *
        0.5,
];

void main() {
  test('finds a pure A4 within 1 cent', () {
    final estimate = detectPitchYin(tone(440), 44100)!;
    expect(centsFromMidi(estimate.frequencyHz, 69).abs(), lessThan(1));
    expect(estimate.confidence, greaterThan(0.95));
  });

  test('every guitar string and a high piano note within ±5 cents', () {
    for (final midi in [40, 45, 50, 55, 59, 64, 76, 84]) {
      final estimate = detectPitchYin(
        tone(midiToFrequencyHz(midi), harmonics: 6),
        44100,
      )!;
      expect(
        centsFromMidi(estimate.frequencyHz, midi).abs(),
        lessThan(5),
        reason: 'MIDI $midi',
      );
    }
  });

  test('does not jump an octave on a tone with a weak fundamental', () {
    final samples = [
      for (var i = 0; i < 2048; i++)
        0.15 * math.sin(2 * math.pi * 110 * i / 44100) +
            0.5 * math.sin(2 * math.pi * 220 * i / 44100) +
            0.3 * math.sin(2 * math.pi * 330 * i / 44100),
    ];
    final estimate = detectPitchYin(samples, 44100)!;
    expect(nearestNote(estimate.frequencyHz).midi, 45); // A2
  });

  test('returns null for noise', () {
    final random = math.Random(1);
    final noise = [for (var i = 0; i < 2048; i++) random.nextDouble() - 0.5];
    expect(detectPitchYin(noise, 44100), isNull);
  });

  test('refuses windows too short for the lowest note', () {
    expect(
      () => detectPitchYin(tone(440, length: 512), 44100),
      throwsArgumentError,
    );
  });
}
