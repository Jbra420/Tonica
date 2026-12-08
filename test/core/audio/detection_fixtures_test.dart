// Runs the app's pitch pipeline on every fixtures/audio/*.wav, checks the
// CLAUDE.md goals and writes name.detected.json for
// tools/evaluate_detection.py.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tonica/core/audio/note_onset_detector.dart';
import 'package:tonica/core/audio/pitch_tracker.dart';
import 'package:tonica/core/models/note_event.dart';

import '../../support/wav.dart';

void main() {
  final wavFiles =
      Directory('fixtures/audio')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.wav'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('there are fixtures', () => expect(wavFiles, isNotEmpty));

  for (final file in wavFiles) {
    test(p.basename(file.path), () {
      final expected = jsonDecode(
        File(p.setExtension(file.path, '.json')).readAsStringSync(),
      ) as Map<String, Object?>;
      final expectedMidi = expected['expectedMidi']! as int;
      final expectedCents = (expected['expectedOffsetCents'] as num? ?? 0)
          .toDouble();

      final wav = readWav(file.path);
      final tracker = PitchTracker(sampleRateHz: wav.sampleRateHz);
      final onsets = NoteOnsetDetector();
      final readings = <PitchReading>[];
      final events = <NoteEvent>[];
      const chunk = 1024;
      for (var start = 0; start < wav.samples.length; start += chunk) {
        final end = math.min(start + chunk, wav.samples.length);
        final timeMs = (end * 1000 / wav.sampleRateHz).round();
        for (final reading in tracker.addSamples(
          wav.samples.sublist(start, end),
          timeMs,
        )) {
          if (reading.hasPitch) readings.add(reading);
          final event = onsets.addReading(reading);
          if (event != null) events.add(event);
        }
      }

      File(p.setExtension(file.path, '.detected.json')).writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'sampleRateHz': wav.sampleRateHz,
          'readings': [
            for (final r in readings)
              {
                'timeMs': r.timestampMs,
                'midi': r.note!.midi,
                'offsetCents': r.note!.offsetCents,
                'confidence': r.confidence,
              },
          ],
          'onsets': [for (final e in events) e.toJson()],
        }),
      );

      expect(readings, isNotEmpty);
      final hits = readings.where((r) => r.note!.midi == expectedMidi).toList();
      expect(hits.length / readings.length, greaterThanOrEqualTo(0.95));
      final errors = [for (final r in hits) r.note!.offsetCents - expectedCents]
        ..sort();
      expect(errors[errors.length ~/ 2].abs(), lessThanOrEqualTo(5));
      expect(events.map((e) => e.midi), [expectedMidi]);
    });
  }
}
