import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/exercises/hold_tracker.dart';
import 'package:tonica/core/models/instrument.dart';

void main() {
  HoldTracker tracker() => HoldTracker(targetMidi: 45, toleranceCents: 10);

  /// One reading every 23 ms, like the mic, from [fromMs] to [toMs].
  void feed(
    HoldTracker t,
    int fromMs,
    int toMs, {
    int? midi = 45,
    double cents = 0,
  }) {
    for (var ms = fromMs; ms <= toMs; ms += 23) {
      t.add(
        timestampMs: ms,
        midi: midi,
        offsetCents: midi == null ? null : cents,
      );
    }
  }

  test('counts the time held in tune', () {
    final t = tracker();
    feed(t, 0, 3013);
    expect(t.isInTune, isTrue);
    expect(t.heldMs, 3013);
    expect(t.bestMs, 3013);
  });

  test('accepts the same note in another octave', () {
    final t = tracker();
    feed(t, 0, 1012, midi: 57, cents: -8);
    expect(t.heldMs, 1012);
  });

  test('a short dropout keeps the hold; a long one restarts it', () {
    final t = tracker();
    feed(t, 0, 1012);
    feed(t, 1035, 1104, midi: null); // 92 ms of silence: within grace
    feed(t, 1127, 2001);
    expect(t.heldMs, 2001);
    feed(t, 2024, 2300, cents: 25); // out of tune for 276 ms
    expect(t.heldMs, 0);
    expect(t.isInTune, isFalse);
    feed(t, 2323, 2783);
    expect(t.heldMs, 460);
    expect(t.bestMs, 2001);
  });

  test('wrong note never counts', () {
    final t = tracker();
    feed(t, 0, 2000, midi: 46);
    expect(t.heldMs, 0);
    expect(t.bestMs, 0);
  });

  test('advanced players get ±5 cents at most', () {
    expect(holdToleranceCentsFor(SkillLevel.beginner, 10), 10);
    expect(holdToleranceCentsFor(SkillLevel.advanced, 10), 5);
    expect(holdToleranceCentsFor(SkillLevel.advanced, 3), 3);
  });
}
