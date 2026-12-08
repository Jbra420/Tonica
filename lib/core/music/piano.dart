import 'package:tonica/core/music/pitch.dart';

const _blackPitchClasses = {1, 3, 6, 8, 10};

bool isBlackKey(int midi) => _blackPitchClasses.contains(pitchClassOf(midi));

/// White keys from [lowMidi] to [highMidi], both included.
List<int> whiteKeysIn(int lowMidi, int highMidi) => [
  for (var midi = lowMidi; midi <= highMidi; midi++)
    if (!isBlackKey(midi)) midi,
];

/// For a black key: how many white keys of the range come before it.
/// The keyboard draws the black key on the line after that white key.
int whiteKeysBefore(int midi, int lowMidi) {
  var count = 0;
  for (var m = lowMidi; m < midi; m++) {
    if (!isBlackKey(m)) count++;
  }
  return count;
}
