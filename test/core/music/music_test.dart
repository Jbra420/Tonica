import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/music/chord.dart';
import 'package:tonica/core/music/guitar_tuning.dart';
import 'package:tonica/core/music/interval.dart';
import 'package:tonica/core/music/piano.dart';
import 'package:tonica/core/music/pitch.dart';

void main() {
  group('pitch', () {
    test('A4 is 440 Hz and C4 about 261.63 Hz', () {
      expect(midiToFrequencyHz(69), 440);
      expect(midiToFrequencyHz(60), closeTo(261.626, 0.001));
      expect(frequencyHzToMidi(440), 69);
    });

    test('nearestNote rounds and reports cents', () {
      final sharpA = nearestNote(midiToFrequencyHz(69.12));
      expect(sharpA.midi, 69);
      expect(sharpA.offsetCents, closeTo(12, 1e-9));
      final flatBflat = nearestNote(midiToFrequencyHz(69.7));
      expect(flatBflat.midi, 70);
      expect(flatBflat.offsetCents, closeTo(-30, 1e-9));
    });

    test('centsFromMidi measures against any note', () {
      expect(centsFromMidi(440, 57), closeTo(1200, 1e-9));
    });

    test('names notes in solfège and letters', () {
      expect(noteName(60), 'Do4');
      expect(noteName(61), 'Do♯4');
      expect(noteName(69, naming: NoteNaming.letters), 'A4');
      expect(noteName(40, naming: NoteNaming.letters), 'E2');
      expect(noteName(21), 'La0');
      expect(pitchClassName(71), 'Si');
    });

    test('pitch classes ignore the octave', () {
      expect(isSamePitchClass(48, 60), isTrue);
      expect(isSamePitchClass(60, 61), isFalse);
      expect(octaveOf(59), 3);
    });
  });

  test('triads: major third 4, minor third 3, fifth 7', () {
    expect(triadMidis(60, ChordQuality.major), [60, 64, 67]);
    expect(triadMidis(57, ChordQuality.minor), [57, 60, 64]);
  });

  group('interval', () {
    test('direction and semitones', () {
      expect(pitchDirectionOf(60, 64), PitchDirection.up);
      expect(pitchDirectionOf(64, 60), PitchDirection.down);
      expect(pitchDirectionOf(60, 60), PitchDirection.same);
      expect(semitonesBetween(64, 60), -4);
    });
  });

  group('guitar tuning', () {
    test('finds the nearest open string with string numbers 6..1', () {
      final lowE = nearestGuitarString(midiToFrequencyHz(40) * 0.995);
      expect(lowE.stringNumber, 6);
      expect(lowE.openMidi, 40);
      expect(lowE.offsetCents, lessThan(0));

      final highE = nearestGuitarString(329.63);
      expect(highE.stringNumber, 1);
      expect(highE.offsetCents.abs(), lessThan(1));

      final g = nearestGuitarString(midiToFrequencyHz(55.3));
      expect(g.stringNumber, 3);
      expect(g.offsetCents, closeTo(30, 1e-9));
    });
  });

  test('guitarPositionsOf lists every string that reaches the note', () {
    expect(guitarPositionsOf(45, maxFret: 5), [
      (stringNumber: 6, fret: 5),
      (stringNumber: 5, fret: 0),
    ]);
    expect(guitarPositionsOf(30), isEmpty);
  });

  group('piano', () {
    test('black keys and white key layout', () {
      expect(isBlackKey(61), isTrue);
      expect(isBlackKey(64), isFalse);
      expect(whiteKeysIn(60, 72), [60, 62, 64, 65, 67, 69, 71, 72]);
      expect(whiteKeysBefore(61, 60), 1);
      expect(whiteKeysBefore(66, 60), 4);
    });
  });
}
