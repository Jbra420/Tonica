import 'package:tonica/core/audio/pitch_tracker.dart';
import 'package:tonica/core/models/note_event.dart';

/// Turns the stream of mic readings into notes: one [NoteEvent] when a
/// note starts, not one every 23 ms while it rings.
///
/// A note "starts" when [stableReadings] readings in a row agree on it.
/// The same note can start again only after silence (or another note),
/// so a held string never answers twice.
class NoteOnsetDetector {
  NoteOnsetDetector({this.stableReadings = 2});

  final int stableReadings;

  int? _candidateMidi;
  final List<PitchReading> _candidate = [];
  int? _lastPublishedMidi;

  /// Feeds one reading; returns a note when one just started.
  NoteEvent? addReading(PitchReading reading) {
    final note = reading.note;
    if (note == null) {
      _candidateMidi = null;
      _candidate.clear();
      _lastPublishedMidi = null;
      return null;
    }
    if (note.midi != _candidateMidi) {
      _candidateMidi = note.midi;
      _candidate.clear();
    }
    _candidate.add(reading);
    if (_candidate.length != stableReadings) return null;
    if (note.midi == _lastPublishedMidi) return null;
    _lastPublishedMidi = note.midi;

    var cents = 0.0;
    var confidence = 0.0;
    for (final r in _candidate) {
      cents += r.note!.offsetCents;
      confidence += r.confidence;
    }
    return NoteEvent(
      midi: note.midi,
      offsetCents: cents / _candidate.length,
      confidence: confidence / _candidate.length,
      source: NoteSource.mic,
      timestampMs: _candidate.first.timestampMs,
    );
  }
}
