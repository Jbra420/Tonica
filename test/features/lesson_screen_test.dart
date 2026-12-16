import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/database.dart';
import 'package:tonica/data/lesson_catalog.dart';
import 'package:tonica/features/lessons/lesson_screen.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/inject.dart';

/// No audio engine in tests: examples "play" instantly.
class _SilentSynth extends Synth {
  final List<List<int>> played = [];

  @override
  Future<void> playSequence(
    List<int> midis, {
    required ToneTimbre timbre,
    int gapMs = 650,
  }) async => played.add(midis);
}

void main() {
  late AttemptRepository attempts;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    attempts = AttemptRepository(TonicaDatabase(NativeDatabase.memory()));
  });

  testWidgets('octave lesson: cards, examples, question saved', (tester) async {
    tester.view
      ..physicalSize = const Size(1200, 2600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final synth = _SilentSynth();
    var hasExited = false;
    await tester.pumpWidget(
      Inject<Synth>(
        value: synth,
        child: Inject<LessonCatalog>(
          // A fresh bundle per test (rootBundle caches futures).
          value: LessonCatalog(bundle: PlatformAssetBundle()),
          child: Inject<AttemptRepository>(
            value: attempts,
            child: MaterialApp(
              locale: const Locale('es'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: LessonScreen(
                lessonId: 'lesson.octave',
                instrument: Instrument.piano,
                onExit: () => hasExited = true,
              ),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 200 && find.text('Siguiente').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('¿Qué es una octava?'), findsOneWidget);
    // The first card plays its example (Do to Do) by itself.
    expect(synth.played, [
      [60, 72],
    ]);
    for (var card = 0; card < 3; card++) {
      await tester.tap(find.text('Siguiente'));
      await tester.pump(const Duration(seconds: 1));
    }
    // The chord example played as a quick strum.
    expect(synth.played, [
      [60, 72],
      [57, 69],
    ]);
    expect(find.text('Pregunta rápida'), findsOneWidget);
    await tester.tap(find.text('880 Hz'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('¡Exacto!'), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    final saved = await tester.runAsync(() => attempts.watchAll().first);
    expect(saved!.single.exerciseId, 'lesson.octave');
    expect(saved.single.isCorrect, isTrue);
    await tester.tap(find.text('Listo'));
    expect(hasExited, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
