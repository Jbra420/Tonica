import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/music/pitch.dart';

/// Measures how long a note is held in tune (RF-13, "Duelo de afinación").
///
/// Fed with every mic reading. A dropout shorter than [graceMs] (a missed
/// window, a tiny wobble) doesn't break the hold; a longer one starts it
/// again from zero.
class HoldTracker {
  HoldTracker({
    required this.targetMidi,
    required this.toleranceCents,
    this.isOctaveIgnored = true,
    this.graceMs = 150,
  });

  final int targetMidi;
  final double toleranceCents;
  final bool isOctaveIgnored;
  final int graceMs;

  int? _startMs;
  int? _lastInTuneMs;
  int _heldMs = 0;
  int _bestMs = 0;

  /// The note held in tune right now, in milliseconds (0 when not).
  int get heldMs => _heldMs;

  /// The longest hold so far.
  int get bestMs => _bestMs;

  /// Whether the last reading was in tune.
  bool isInTune = false;

  /// Adds one reading: [midi] and [offsetCents] are null when the mic
  /// heard no clear pitch.
  void add({required int timestampMs, int? midi, double? offsetCents}) {
    isInTune =
        midi != null &&
        offsetCents != null &&
        offsetCents.abs() <= toleranceCents &&
        (isOctaveIgnored
            ? isSamePitchClass(midi, targetMidi)
            : midi == targetMidi);
    final last = _lastInTuneMs;
    final isWithinGrace = last != null && timestampMs - last <= graceMs;
    if (isInTune) {
      if (_startMs == null || !isWithinGrace) _startMs = timestampMs;
      _lastInTuneMs = timestampMs;
      _heldMs = timestampMs - _startMs!;
      if (_heldMs > _bestMs) _bestMs = _heldMs;
    } else if (!isWithinGrace) {
      _startMs = null;
      _heldMs = 0;
    }
  }
}

/// The duel is stricter for advanced players: ±5 cents at most, the
/// tuner's own goal.
double holdToleranceCentsFor(SkillLevel level, double baseCents) =>
    level == SkillLevel.advanced && baseCents > 5 ? 5 : baseCents;
