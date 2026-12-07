import 'package:tonica/core/music/pitch.dart';

/// Open strings in standard tuning, from the 6th (low E2) to the 1st (E4).
const List<int> standardGuitarTuningMidi = [40, 45, 50, 55, 59, 64];

/// A guitar string and how far a played frequency is from it.
typedef StringReading = ({int stringNumber, int openMidi, double offsetCents});

/// The open string closest to [frequencyHz], for the tuner's string
/// guide. `stringNumber` follows guitar convention: 6 is the low E.
StringReading nearestGuitarString(
  double frequencyHz, {
  List<int> tuningMidi = standardGuitarTuningMidi,
}) {
  final exact = frequencyHzToMidi(frequencyHz);
  var bestIndex = 0;
  for (var i = 1; i < tuningMidi.length; i++) {
    final isCloser =
        (exact - tuningMidi[i]).abs() < (exact - tuningMidi[bestIndex]).abs();
    if (isCloser) bestIndex = i;
  }
  final openMidi = tuningMidi[bestIndex];
  return (
    stringNumber: tuningMidi.length - bestIndex,
    openMidi: openMidi,
    offsetCents: (exact - openMidi) * 100,
  );
}
