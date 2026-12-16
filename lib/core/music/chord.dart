/// The two chord colours of "¿Mayor o menor?" (RF-12).
enum ChordQuality { major, minor }

/// The three notes of a root-position triad on [rootMidi]: root, third
/// (4 semitones for major, 3 for minor) and fifth (7 semitones).
List<int> triadMidis(int rootMidi, ChordQuality quality) => [
  rootMidi,
  rootMidi + (quality == ChordQuality.major ? 4 : 3),
  rootMidi + 7,
];
