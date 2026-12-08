import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/audio/audio_level.dart';
import 'package:tonica/core/audio/note_sources.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/audio/yin_detector.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/music/pitch.dart';

void main() {
  group('note sources', () {
    test('MIDI note-on and touch give the same note, exact', () {
      final midi = noteEventFromMidi(note: 60, velocity: 90, timestampMs: 5)!;
      final touch = noteEventFromTouch(midi: 60, timestampMs: 5);
      expect(midi.source, NoteSource.midi);
      expect(touch.source, NoteSource.touch);
      for (final e in [midi, touch]) {
        expect(e.midi, 60);
        expect(e.offsetCents, 0);
        expect(e.confidence, 1);
      }
      expect(midi.velocity, 90);
    });

    test('velocity 0 is a note-off, not a note', () {
      expect(noteEventFromMidi(note: 60, velocity: 0, timestampMs: 0), isNull);
    });
  });

  group('tone synth', () {
    for (final timbre in ToneTimbre.values) {
      for (final midi in [40, 60, 76]) {
        test('${timbre.name} $midi is in tune (YIN, ±5 cents)', () {
          final samples = renderTone(midi, timbre: timbre);
          final window = samples.sublist(4410, 4410 + 2048);
          final estimate = detectPitchYin(window, 44100)!;
          expect(centsFromMidi(estimate.frequencyHz, midi).abs(), lessThan(5));
          expect(rmsDb(window), greaterThan(-30));
        });
      }
    }

    test('stays in −1..1 and fades out to silence', () {
      final samples = renderTone(45, timbre: ToneTimbre.guitar);
      expect(samples.every((s) => s.abs() <= 1), isTrue);
      expect(samples.last.abs(), lessThan(1e-3));
    });

    test('encodes a valid WAV header', () {
      final wav = encodeWav16(renderTone(60, timbre: ToneTimbre.piano), 44100);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(wav.length, 44 + 44100 * 1200 ~/ 1000 * 2);
    });
  });
}
