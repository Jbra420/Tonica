import 'package:tonica/core/models/json_reader.dart';

/// Where a note came from. Games never look at this; only stats do.
enum NoteSource { mic, midi, touch }

/// One note played on any input. Every source (microphone, MIDI keyboard,
/// on-screen instrument) turns what it hears into this type and publishes
/// it on the `NoteBus`.
class NoteEvent {
  const NoteEvent({
    required this.midi,
    required this.offsetCents,
    required this.confidence,
    required this.source,
    required this.timestampMs,
    this.velocity,
  });

  factory NoteEvent.fromJson(Object? json) {
    final r = JsonReader(json, 'noteEvent');
    return NoteEvent(
      midi: r.midi('midi'),
      offsetCents: r.number('offsetCents'),
      confidence: r.number('confidence'),
      source: r.enumValue('source', NoteSource.values),
      timestampMs: r.integer('timestampMs'),
      velocity: r.optionalInteger('velocity'),
    );
  }

  /// 0–127.
  final int midi;

  /// Distance from [midi] in cents (−50..50). Always 0 for MIDI and touch.
  final double offsetCents;

  /// 0–1. Always 1 for MIDI and touch.
  final double confidence;

  /// 1–127 for MIDI; null when the source has no velocity.
  final int? velocity;
  final NoteSource source;

  /// Milliseconds since the epoch when the note started.
  final int timestampMs;

  Map<String, Object?> toJson() => {
    'midi': midi,
    'offsetCents': offsetCents,
    'confidence': confidence,
    'source': source.name,
    'timestampMs': timestampMs,
    if (velocity != null) 'velocity': velocity,
  };

  @override
  String toString() => 'NoteEvent(${toJson()})';
}
