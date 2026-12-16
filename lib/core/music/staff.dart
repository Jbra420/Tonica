import 'package:tonica/core/music/pitch.dart';

/// Where a note sits on a treble-clef staff (RF-15).
///
/// `step` counts lines and spaces from the bottom line (E4 = 0): F4 is 1
/// (first space), G4 is 2 (second line)… F5 is 8 (top line). Black keys
/// are spelled with a sharp on the note below (C♯ sits on C).
typedef StaffPosition = ({int step, bool isSharp});

// Letter index (C=0 … B=6) and sharp, per pitch class.
const _spelling = <(int, bool)>[
  (0, false),
  (0, true),
  (1, false),
  (1, true),
  (2, false),
  (3, false),
  (3, true),
  (4, false),
  (4, true),
  (5, false),
  (5, true),
  (6, false),
];

/// E4 as letters counted from C−1: octave 4 × 7 + E (2).
const int _bottomLineDiatonic = 4 * 7 + 2;

StaffPosition staffPositionOf(int midi) {
  final (letter, isSharp) = _spelling[pitchClassOf(midi)];
  return (
    step: octaveOf(midi) * 7 + letter - _bottomLineDiatonic,
    isSharp: isSharp,
  );
}

/// The five lines are steps 0, 2, 4, 6 and 8.
const staffTopStep = 8;

/// Short extra lines a note needs above or below the staff: C4 (−2)
/// needs one at −2; A5 (10) needs one at 10; B5 (11) too.
List<int> ledgerStepsFor(int step) => [
  for (var s = -2; s >= step; s -= 2) s,
  for (var s = staffTopStep + 2; s <= step; s += 2) s,
];
