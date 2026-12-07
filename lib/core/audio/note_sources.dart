import 'package:tonica/core/models/note_event.dart';

/// A MIDI note-on as a [NoteEvent]. Returns null for velocity 0, which
/// MIDI uses as note-off. MIDI notes are exact: 0 cents, full confidence.
NoteEvent? noteEventFromMidi({
  required int note,
  required int velocity,
  required int timestampMs,
}) {
  if (velocity <= 0 || note < 0 || note > 127) return null;
  return NoteEvent(
    midi: note,
    offsetCents: 0,
    confidence: 1,
    velocity: velocity.clamp(1, 127),
    source: NoteSource.midi,
    timestampMs: timestampMs,
  );
}

/// A tap on an on-screen instrument as a [NoteEvent]. Same shape as MIDI,
/// so games cannot tell them apart.
NoteEvent noteEventFromTouch({required int midi, required int timestampMs}) =>
    NoteEvent(
      midi: midi,
      offsetCents: 0,
      confidence: 1,
      source: NoteSource.touch,
      timestampMs: timestampMs,
    );
