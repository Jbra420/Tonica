import 'package:drift/drift.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/data/database.dart';

/// Saves every answered question on the device (RF-08).
class AttemptRepository {
  AttemptRepository(this._db);

  final TonicaDatabase _db;

  Future<int> add(Attempt a) => _db
      .into(_db.attemptTable)
      .insert(
        AttemptTableCompanion.insert(
          exerciseId: a.exerciseId,
          kind: a.kind,
          instrument: a.instrument,
          isCorrect: a.isCorrect,
          responseTimeMs: a.responseTimeMs,
          createdAtMs: a.createdAtMs,
          source: Value(a.source),
          expectedMidi: Value(a.expectedMidi),
          receivedMidi: Value(a.receivedMidi),
          offsetCents: Value(a.offsetCents),
          correctOption: Value(a.correctOption),
          chosenOption: Value(a.chosenOption),
        ),
      );

  /// Every attempt, oldest first; emits again after each insert.
  Stream<List<Attempt>> watchAll() =>
      (_db.select(_db.attemptTable)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]))
          .watch()
          .map((rows) => rows.map(_toAttempt).toList());

  Attempt _toAttempt(AttemptRow r) => Attempt(
    id: r.id,
    exerciseId: r.exerciseId,
    kind: r.kind,
    instrument: r.instrument,
    isCorrect: r.isCorrect,
    responseTimeMs: r.responseTimeMs,
    createdAtMs: r.createdAtMs,
    source: r.source,
    expectedMidi: r.expectedMidi,
    receivedMidi: r.receivedMidi,
    offsetCents: r.offsetCents,
    correctOption: r.correctOption,
    chosenOption: r.chosenOption,
  );
}
