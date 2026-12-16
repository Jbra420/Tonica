import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/database.dart';
import 'package:tonica/data/exercise_catalog.dart';
import 'package:tonica/features/exercise/daily_session_screen.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/midi_input.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/inject.dart';

/// No audio engine in tests: the stimulus "plays" instantly.
class _SilentSynth extends Synth {
  @override
  Future<void> warmUp(Iterable<int> midis, ToneTimbre timbre) async {}

  @override
  void play(int midi, {required ToneTimbre timbre, double volume = 0.9}) {}

  @override
  Future<void> playSequence(
    List<int> midis, {
    required ToneTimbre timbre,
    int gapMs = 650,
  }) async {}
}

void main() {
  late AttemptRepository attempts;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    attempts = AttemptRepository(TonicaDatabase(NativeDatabase.memory()));
  });

  Future<void> pumpSession(WidgetTester tester, Instrument instrument) async {
    tester.view
      ..physicalSize = const Size(1200, 2600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final bus = NoteBus();
    await tester.pumpWidget(
      Inject<NoteBus>(
        value: bus,
        child: Inject<MidiInput>(
          value: MidiInput(bus),
          child: Inject<Synth>(
            value: _SilentSynth(),
            child: Inject<ExerciseCatalog>(
              // A fresh bundle per test: rootBundle caches its futures in
              // the previous test's fake clock, where they never finish.
              value: ExerciseCatalog(bundle: PlatformAssetBundle()),
              child: Inject<AttemptRepository>(
                value: attempts,
                child: MaterialApp(
                  locale: const Locale('es'),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: DailySessionScreen(
                    instrument: instrument,
                    level: SkillLevel.beginner,
                    tuneStep: (onDone) => TextButton(
                      onPressed: onDone,
                      child: const Text('tune step'),
                    ),
                    onExit: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The plan loads the catalog and the history for real (outside the
    // fake test clock).
    for (var i = 0; i < 200 && find.text('¡Empezar!').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('guitar: the plan starts with tuning', (tester) async {
    await pumpSession(tester, Instrument.guitar);
    expect(find.text('Tu sesión de hoy'), findsOneWidget);
    expect(find.text('Afinar'), findsOneWidget);
    expect(find.text('Oído'), findsOneWidget);
    expect(find.text('Técnica'), findsOneWidget);
    await tester.tap(find.text('¡Empezar!'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('tune step'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('piano: the ear game leads to the technique game', (
    tester,
  ) async {
    await pumpSession(tester, Instrument.piano);
    expect(find.text('Afinar'), findsNothing);
    await tester.tap(find.text('¡Empezar!'));
    await tester.pump(const Duration(seconds: 1));
    // Neither ear game was played: the first in the catalog,
    // "¿Mayor o menor?", shortened to 6 questions. It can end sooner if
    // its 3 lives run out.
    expect(find.text('¿Mayor o menor?'), findsOneWidget);
    var answers = 0;
    while (answers < 6 && find.text('Siguiente').evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Mayor'));
      answers++;
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(seconds: 2));
    await tester.ensureVisible(find.text('Siguiente'));
    await tester.tap(find.text('Siguiente'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('¡Tócala antes de que caiga!'), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    expect(
      await tester.runAsync(() => attempts.watchAll().first),
      hasLength(answers),
    );
    await unmount(tester);
  });
}
