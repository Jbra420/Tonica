import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/json_reader.dart';
import 'package:tonica/core/models/note_event.dart';

/// One answered question, saved on the device (RF-08). Stats, XP and
/// streaks are computed from these rows, never stored.
class Attempt {
  const Attempt({
    required this.exerciseId,
    required this.kind,
    required this.instrument,
    required this.isCorrect,
    required this.responseTimeMs,
    required this.createdAtMs,
    this.id,
    this.source,
    this.expectedMidi,
    this.receivedMidi,
    this.offsetCents,
    this.correctOption,
    this.chosenOption,
    this.isTrusted = false,
    this.holdMs,
  });

  factory Attempt.fromJson(Object? json) {
    final r = JsonReader(json, 'attempt');
    return Attempt(
      id: r.optionalInteger('id'),
      exerciseId: r.string('exerciseId'),
      kind: r.enumValue('kind', ExerciseKind.values),
      instrument: r.enumValue('instrument', Instrument.values),
      isCorrect: r.boolean('isCorrect'),
      responseTimeMs: r.integer('responseTimeMs'),
      createdAtMs: r.integer('createdAtMs'),
      source: r.has('source') ? r.enumValue('source', NoteSource.values) : null,
      expectedMidi: r.has('expectedMidi') ? r.midi('expectedMidi') : null,
      receivedMidi: r.has('receivedMidi') ? r.midi('receivedMidi') : null,
      offsetCents: r.optionalNumber('offsetCents'),
      correctOption: r.optionalString('correctOption'),
      chosenOption: r.optionalString('chosenOption'),
      isTrusted: r.has('isTrusted') && r.boolean('isTrusted'),
      holdMs: r.optionalInteger('holdMs'),
    );
  }

  /// Database row id; null until saved.
  final int? id;
  final String exerciseId;
  final ExerciseKind kind;
  final Instrument instrument;
  final bool isCorrect;
  final int responseTimeMs;
  final int createdAtMs;

  /// Null for answers given with on-screen option buttons.
  final NoteSource? source;
  final int? expectedMidi;
  final int? receivedMidi;
  final double? offsetCents;
  final String? correctOption;
  final String? chosenOption;

  /// The player said "La toqué bien" after the mic missed it: counted as
  /// correct, but marked so detection problems can be measured.
  final bool isTrusted;

  /// Longest time the note was held in tune ("Duelo de afinación").
  final int? holdMs;

  /// This answer marked right by the player ("confiar en mí").
  Attempt asTrusted() => Attempt(
    id: id,
    exerciseId: exerciseId,
    kind: kind,
    instrument: instrument,
    isCorrect: true,
    responseTimeMs: responseTimeMs,
    createdAtMs: createdAtMs,
    source: source,
    expectedMidi: expectedMidi,
    receivedMidi: receivedMidi,
    offsetCents: offsetCents,
    correctOption: correctOption,
    chosenOption: chosenOption,
    isTrusted: true,
    holdMs: holdMs,
  );

  Map<String, Object?> toJson() => {
    if (id != null) 'id': id,
    'exerciseId': exerciseId,
    'kind': kind.name,
    'instrument': instrument.name,
    'isCorrect': isCorrect,
    'responseTimeMs': responseTimeMs,
    'createdAtMs': createdAtMs,
    if (source != null) 'source': source!.name,
    if (expectedMidi != null) 'expectedMidi': expectedMidi,
    if (receivedMidi != null) 'receivedMidi': receivedMidi,
    if (offsetCents != null) 'offsetCents': offsetCents,
    if (correctOption != null) 'correctOption': correctOption,
    if (chosenOption != null) 'chosenOption': chosenOption,
    if (isTrusted) 'isTrusted': true,
    'holdMs': ?holdMs,
  };
}
