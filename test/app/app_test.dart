import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/app/app.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/database.dart';
import 'package:tonica/data/exercise_catalog.dart';
import 'package:tonica/data/lesson_catalog.dart';
import 'package:tonica/data/profile_repository.dart';
import 'package:tonica/platform/daily_reminder.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/ui/inject.dart';

/// Records what would be scheduled instead of calling the plugin.
class _FakeReminder extends DailyReminder {
  int? scheduledMinutes;

  @override
  bool get isSupported => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule({
    required int minutesOfDay,
    required String title,
    required String body,
    required String channelName,
  }) async => scheduledMinutes = minutesOfDay;

  @override
  Future<void> cancel() async => scheduledMinutes = null;
}

void main() {
  late TonicaDatabase db;
  late ProfileRepository profiles;
  late _FakeReminder reminder;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = TonicaDatabase(NativeDatabase.memory());
    profiles = ProfileRepository(db);
    reminder = _FakeReminder();
  });
  // The in-memory database is dropped with the test; closing it while a
  // drift stream query is pending in the fake test clock would hang.

  Future<void> pumpApp(WidgetTester tester) async {
    // A phone-sized screen.
    tester.view
      ..physicalSize = const Size(1200, 2600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final bus = NoteBus();
    await tester.pumpWidget(
      Inject<NoteBus>(
        value: bus,
        child: Inject<MicInput>(
          value: MicInput(bus),
          child: Inject<ExerciseCatalog>(
            value: ExerciseCatalog(),
            child: Inject<LessonCatalog>(
              // A fresh bundle per test: rootBundle caches its futures in
              // the previous test's fake clock, where they never finish.
              value: LessonCatalog(bundle: PlatformAssetBundle()),
              child: Inject<ProfileRepository>(
                value: profiles,
                child: Inject<AttemptRepository>(
                  value: AttemptRepository(db),
                  child: Inject<DailyReminder>(
                    value: reminder,
                    child: TonicaApp(profile: profiles.current),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// drift closes its stream queries on a short timer: let it run.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('first run: onboarding creates the profile (RF-01)', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('¡Hola! Soy Tono'), findsOneWidget);
    await tapText(tester, 'Empezar');
    await tapText(tester, 'Piano');
    await tapText(tester, 'Continuar');
    await tapText(tester, 'Sé algo');
    await tapText(tester, 'Continuar');
    // The mic step can be skipped (piano players may use touch or MIDI).
    await tapText(tester, 'Ahora no');
    await tester.runAsync(() async {
      await tester.tap(find.text('¡A jugar!'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(profiles.current.value?.instrument, Instrument.piano);
    expect(profiles.current.value?.level, SkillLevel.intermediate);
    expect(find.text('¿Jugamos un rato?'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('with a profile the app opens on home', (tester) async {
    await tester.runAsync(
      () => profiles.save(
        const Profile(
          instrument: Instrument.guitar,
          level: SkillLevel.beginner,
          createdAtMs: 0,
        ),
      ),
    );
    await pumpApp(tester);
    expect(find.text('Nivel 1'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Afinador'), 200);
    expect(find.text('Afinador'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the daily reminder is turned on from home (RF-11)', (
    tester,
  ) async {
    await tester.runAsync(
      () => profiles.save(
        const Profile(
          instrument: Instrument.piano,
          level: SkillLevel.beginner,
          createdAtMs: 0,
        ),
      ),
    );
    await pumpApp(tester);
    await tapText(tester, 'Activar recordatorio diario');
    expect(find.text('Recordarme cada día'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Recordarme cada día'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump(const Duration(milliseconds: 600));
    expect(reminder.scheduledMinutes, 19 * 60);
    expect(profiles.current.value?.reminderMinutes, 19 * 60);
    expect(find.text('Hora del recordatorio'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('"Compartir mis datos" shows the anonymous summary', (
    tester,
  ) async {
    await tester.runAsync(
      () => profiles.save(
        const Profile(
          instrument: Instrument.guitar,
          level: SkillLevel.beginner,
          createdAtMs: 0,
        ),
      ),
    );
    await pumpApp(tester);
    // Lessons load from the bundle and make the list longer: let them.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(find.text('Compartir mis datos'), 200);
    await tapText(tester, 'Compartir mis datos');
    expect(find.textContaining('tonica-usage-1'), findsOneWidget);
    expect(find.text('Compartir'), findsOneWidget);
    await unmount(tester);
  });
}
