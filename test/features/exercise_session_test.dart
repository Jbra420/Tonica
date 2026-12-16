import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/pitch_tracker.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/music/pitch.dart';
import 'package:tonica/features/exercise/exercise_session.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/platform/midi_input.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/game_stage/session_results.dart';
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

/// A mic that is "on" without hardware; tests push readings by hand.
class _FakeMic extends MicInput {
  _FakeMic(super._bus) {
    isCalibrated = true;
  }

  @override
  Future<void> start() async => status.value = MicStatus.listening;

  @override
  Future<void> stop() async => status.value = MicStatus.off;
}

ExerciseDefinition _load(String id) => ExerciseDefinition.fromJson(
  jsonDecode(File('content/exercises/$id.json').readAsStringSync()),
);

void main() {
  Future<List<Attempt>> pumpSession(
    WidgetTester tester,
    ExerciseDefinition definition, {
    Instrument instrument = Instrument.piano,
    MicInput? mic,
  }) async {
    final attempts = <Attempt>[];
    final bus = NoteBus();
    await tester.pumpWidget(
      Inject<NoteBus>(
        value: bus,
        child: Inject<MicInput>(
          value: mic ?? _FakeMic(bus),
          child: Inject<MidiInput>(
            value: MidiInput(bus),
            child: Inject<Synth>(
              value: _SilentSynth(),
              child: MaterialApp(
                locale: const Locale('es'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: ExerciseSession(
                  definition: definition,
                  instrument: instrument,
                  level: SkillLevel.beginner,
                  onRepeat: () {},
                  onExit: () {},
                  onAttempt: attempts.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return attempts;
  }

  testWidgets('"¿Sube o baja?" runs every question to the results', (
    tester,
  ) async {
    final definition = _load('ear.pitch-direction');
    final attempts = await pumpSession(tester, definition);
    for (var i = 0; i < definition.questionCount; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Sube'));
      await tester.pump(const Duration(milliseconds: 2100));
    }
    await tester.pump(const Duration(seconds: 2));
    expect(attempts, hasLength(definition.questionCount));
    expect(find.byType(SessionResults), findsOneWidget);
  });

  testWidgets('"¿Mayor o menor?" ends when the 3 lives run out', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final attempts = await pumpSession(tester, _load('ear.chord-quality'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Te quedan 3 vidas'), findsOneWidget);
    while (find.byType(SessionResults).evaluate().isEmpty) {
      await tester.tap(find.text('Mayor'));
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pump(const Duration(milliseconds: 500));
    }
    final wrong = attempts.where((a) => !a.isCorrect).length;
    if (wrong == 3) {
      expect(find.text('Te quedaste sin vidas'), findsOneWidget);
    } else {
      expect(attempts, hasLength(10));
    }
    handle.dispose();
  });

  testWidgets('"Duelo de afinación": holding the note fills the ring', (
    tester,
  ) async {
    final mic = _FakeMic(NoteBus());
    final attempts = await pumpSession(
      tester,
      _load('tune.hold-duel'),
      instrument: Instrument.guitar,
      mic: mic,
    );
    // Tono plays the note, then the mic opens.
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('¡Sostenla afinada!'), findsOneWidget);
    // The ring shows the target's name: find which pitch class it is.
    final pitchClass = [for (var pc = 0; pc < 12; pc++) pc].firstWhere(
      (pc) => find.text(pitchClassName(60 + pc)).evaluate().isNotEmpty,
    );
    final midi = 48 + pitchClass;
    // A held, slightly sharp note (+3 cents) for 3.2 s.
    for (var ms = 0; ms <= 3200 && attempts.isEmpty; ms += 23) {
      mic.reading.value = PitchReading(
        levelDb: -20,
        timestampMs: 100000 + ms,
        frequencyHz: 440 * pow(2, (midi + 0.03 - 69) / 12).toDouble(),
        confidence: 0.95,
      );
      await tester.pump(const Duration(milliseconds: 23));
    }
    expect(attempts.single.isCorrect, isTrue);
    expect(attempts.single.holdMs, greaterThanOrEqualTo(3000));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Aguantaste 3,'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"Encuentra la tecla": the falling note times out', (
    tester,
  ) async {
    final attempts = await pumpSession(tester, _load('ear.note-catch'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('¡Tócala antes de que caiga!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('¡Se acabó el tiempo!'), findsOneWidget);
    expect(attempts.single.isCorrect, isFalse);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox());
  });
}
