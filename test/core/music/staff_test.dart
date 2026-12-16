import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/music/staff.dart';

void main() {
  test('lines and spaces of the treble clef', () {
    expect(staffPositionOf(64).step, 0); // E4, bottom line
    expect(staffPositionOf(65).step, 1); // F4
    expect(staffPositionOf(67).step, 2); // G4, the clef's line
    expect(staffPositionOf(77).step, 8); // F5, top line
    expect(staffPositionOf(60).step, -2); // C4, below the staff
    expect(staffPositionOf(79).step, 9); // G5, above the top line
    expect(staffPositionOf(81).step, 10); // A5
    expect(staffPositionOf(72).step, 5); // C5
  });

  test('black keys are sharps on the note below', () {
    expect(staffPositionOf(61), (step: -2, isSharp: true)); // C♯4
    expect(staffPositionOf(66), (step: 1, isSharp: true)); // F♯4
    expect(staffPositionOf(64).isSharp, isFalse);
  });

  test('ledger lines above and below', () {
    expect(ledgerStepsFor(4), isEmpty);
    expect(ledgerStepsFor(-1), isEmpty); // D4 hangs under the staff
    expect(ledgerStepsFor(-2), [-2]); // C4
    expect(ledgerStepsFor(-4), [-2, -4]); // A3
    expect(ledgerStepsFor(9), isEmpty); // G5
    expect(ledgerStepsFor(10), [10]); // A5
    expect(ledgerStepsFor(11), [10]); // B5
  });
}
