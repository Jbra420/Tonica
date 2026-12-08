/// Whether the second of two notes is higher, lower or the same.
enum PitchDirection { up, down, same }

PitchDirection pitchDirectionOf(int firstMidi, int secondMidi) {
  if (secondMidi > firstMidi) return PitchDirection.up;
  if (secondMidi < firstMidi) return PitchDirection.down;
  return PitchDirection.same;
}

/// Semitones from [fromMidi] to [toMidi]; negative when going down.
int semitonesBetween(int fromMidi, int toMidi) => toMidi - fromMidi;
