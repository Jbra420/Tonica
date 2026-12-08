import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/database.dart';
import 'package:tonica/data/profile_repository.dart';

void main() {
  late TonicaDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = TonicaDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  test('profile: none at first, then saved and updated', () async {
    final repo = ProfileRepository(db);
    expect(await repo.load(), isNull);
    const profile = Profile(
      instrument: Instrument.guitar,
      level: SkillLevel.intermediate,
      createdAtMs: 1000,
    );
    await repo.save(profile);
    await repo.saveNoiseFloor(-55.5);

    final again = ProfileRepository(db);
    final loaded = await again.load();
    expect(loaded?.instrument, Instrument.guitar);
    expect(loaded?.level, SkillLevel.intermediate);
    expect(loaded?.noiseFloorDb, -55.5);
    expect(again.current.value, isNotNull);
  });

  test('profile: the reminder time is saved and can be turned off', () async {
    final repo = ProfileRepository(db);
    const profile = Profile(
      instrument: Instrument.piano,
      level: SkillLevel.beginner,
      createdAtMs: 1000,
      noiseFloorDb: -50,
    );
    await repo.save(profile.withReminder(19 * 60));
    expect((await ProfileRepository(db).load())?.reminderMinutes, 1140);

    await repo.save(repo.current.value!.withReminder(null));
    final loaded = await ProfileRepository(db).load();
    expect(loaded?.reminderMinutes, isNull);
    expect(loaded?.noiseFloorDb, -50);
  });

  test('schema 1 databases gain the reminder column', () async {
    final old = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE profile (id INTEGER NOT NULL PRIMARY KEY, '
          'instrument TEXT NOT NULL, level TEXT NOT NULL, '
          'created_at_ms INTEGER NOT NULL, noise_floor_db REAL)',
        )
        ..execute(
          "INSERT INTO profile VALUES (1, 'guitar', 'beginner', 5, NULL)",
        )
        ..execute('PRAGMA user_version = 1'),
    );
    final upgraded = TonicaDatabase(old);
    addTearDown(upgraded.close);
    final loaded = await ProfileRepository(upgraded).load();
    expect(loaded?.instrument, Instrument.guitar);
    expect(loaded?.reminderMinutes, isNull);
  });

  test('attempts are saved with every field and watched in order', () async {
    final repo = AttemptRepository(db);
    const a = Attempt(
      exerciseId: 'ear.note-catch',
      kind: ExerciseKind.playNote,
      instrument: Instrument.piano,
      isCorrect: false,
      responseTimeMs: 1234,
      createdAtMs: 2000,
      source: NoteSource.midi,
      expectedMidi: 60,
      receivedMidi: 62,
      offsetCents: 0,
    );
    await repo.add(a);
    await repo.add(
      const Attempt(
        exerciseId: 'ear.pitch-direction',
        kind: ExerciseKind.chooseAnswer,
        instrument: Instrument.piano,
        isCorrect: true,
        responseTimeMs: 800,
        createdAtMs: 1000,
        correctOption: 'up',
        chosenOption: 'up',
      ),
    );
    final all = await repo.watchAll().first;
    expect(all.map((x) => x.createdAtMs), [1000, 2000]);
    final saved = all.last;
    expect(saved.id, isNotNull);
    expect(saved.toJson()..remove('id'), a.toJson());
  });
}
