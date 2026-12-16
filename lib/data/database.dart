import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';

// drift writes the code for these tables into database.g.dart. After
// changing a table run `dart run build_runner build`, raise
// [TonicaDatabase.schemaVersion] and add a step to `migration`.
part 'database.g.dart';

/// The single local user (RF-01). Always row id 1.
@DataClassName('ProfileRow')
class ProfileTable extends Table {
  @override
  String get tableName => 'profile';

  IntColumn get id => integer()();
  // `textEnum` stores the enum's name ('guitar'), so reordering the enum
  // never corrupts saved rows.
  TextColumn get instrument => textEnum<Instrument>()();
  TextColumn get level => textEnum<SkillLevel>()();
  IntColumn get createdAtMs => integer()();
  RealColumn get noiseFloorDb => real().nullable()();

  /// Added in schema 2 (RF-11).
  IntColumn get reminderMinutes => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One answered question (RF-08). XP, levels and streaks are computed
/// from these rows.
@DataClassName('AttemptRow')
class AttemptTable extends Table {
  @override
  String get tableName => 'attempt';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get exerciseId => text()();
  TextColumn get kind => textEnum<ExerciseKind>()();
  TextColumn get instrument => textEnum<Instrument>()();
  BoolColumn get isCorrect => boolean()();
  IntColumn get responseTimeMs => integer()();
  IntColumn get createdAtMs => integer()();
  TextColumn get source => textEnum<NoteSource>().nullable()();
  IntColumn get expectedMidi => integer().nullable()();
  IntColumn get receivedMidi => integer().nullable()();
  RealColumn get offsetCents => real().nullable()();
  TextColumn get correctOption => text().nullable()();
  TextColumn get chosenOption => text().nullable()();

  /// Added in schema 3: "La toqué bien" (trust me).
  BoolColumn get isTrusted => boolean().withDefault(const Constant(false))();

  /// Added in schema 4: how long a note was held in tune (RF-13).
  IntColumn get holdMs => integer().nullable()();
}

@DriftDatabase(tables: [ProfileTable, AttemptTable])
class TonicaDatabase extends _$TonicaDatabase {
  /// Tests pass an in-memory executor.
  TonicaDatabase(super.e);

  /// The app's database file. On the web it lives in the browser
  /// (OPFS or IndexedDB) using web/sqlite3.wasm and web/drift_worker.js.
  TonicaDatabase.onDevice()
    : super(
        driftDatabase(
          name: 'tonica',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await m.createIndex(
        Index(
          'attempt_created_at',
          'CREATE INDEX attempt_created_at ON attempt (created_at_ms)',
        ),
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(profileTable, profileTable.reminderMinutes);
      }
      if (from < 3) {
        await m.addColumn(attemptTable, attemptTable.isTrusted);
      }
      if (from < 4) {
        await m.addColumn(attemptTable, attemptTable.holdMs);
      }
    },
  );
}
