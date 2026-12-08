import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/progress/daily_session_plan.dart';

void main() {
  ExerciseDefinition exercise(
    String id,
    ExerciseKind kind, {
    List<Instrument> instruments = Instrument.values,
    int questionCount = 10,
  }) => ExerciseDefinition(
    id: id,
    titleKey: 't',
    instructionsKey: 'i',
    instruments: instruments,
    questionCount: questionCount,
    params: switch (kind) {
      ExerciseKind.chooseAnswer => const ChooseAnswerParams(
        questionType: ChooseAnswerQuestionType.pitchDirection,
        range: MidiRange(55, 79),
        minIntervalSemitones: 2,
        maxIntervalSemitones: 7,
      ),
      _ => const PlayNoteParams(
        stimulus: Stimulus.sound,
        noteRanges: {
          Instrument.guitar: MidiRange(40, 64),
          Instrument.piano: MidiRange(60, 72),
        },
        isOctaveIgnored: true,
        toleranceCents: 40,
      ),
    },
  );

  Attempt answer(String id, {required bool isCorrect, int atMs = 1000}) =>
      Attempt(
        exerciseId: id,
        kind: ExerciseKind.playNote,
        instrument: Instrument.guitar,
        isCorrect: isCorrect,
        responseTimeMs: 800,
        createdAtMs: atMs,
      );

  final direction = exercise('ear.pitch-direction', ExerciseKind.chooseAnswer);
  final noteCatch = exercise('ear.note-catch', ExerciseKind.playNote);

  test('guitar: tune, ear game, technique game, shortened', () {
    final plan = planDailySession(
      instrument: Instrument.guitar,
      exercises: [noteCatch, direction],
      attempts: const [],
    );
    expect(
      [for (final s in plan) s.block],
      [SessionBlock.tune, SessionBlock.ear, SessionBlock.technique],
    );
    expect(plan[1].exercise!.id, 'ear.pitch-direction');
    expect(plan[2].exercise!.id, 'ear.note-catch');
    expect(plan[2].exercise!.questionCount, sessionQuestionCount);
  });

  test('piano skips tuning; blocks without a game are left out', () {
    final plan = planDailySession(
      instrument: Instrument.piano,
      exercises: [noteCatch],
      attempts: const [],
    );
    expect([for (final s in plan) s.block], [SessionBlock.technique]);
  });

  test('only exercises for the instrument are planned', () {
    final pianoOnly = exercise(
      'read.staff',
      ExerciseKind.playNote,
      instruments: [Instrument.piano],
    );
    final plan = planDailySession(
      instrument: Instrument.guitar,
      exercises: [pianoOnly],
      attempts: const [],
    );
    expect([for (final s in plan) s.block], [SessionBlock.tune]);
  });

  test('the game that costs the most is repeated', () {
    final scales = exercise('tech.scales', ExerciseKind.playNote);
    final plan = planDailySession(
      instrument: Instrument.guitar,
      exercises: [noteCatch, scales],
      attempts: [
        answer('ear.note-catch', isCorrect: true),
        answer('ear.note-catch', isCorrect: false),
        answer('tech.scales', isCorrect: true),
        answer('tech.scales', isCorrect: true),
      ],
    );
    expect(plan.last.exercise!.id, 'ear.note-catch');
  });

  test('a game never played comes before one already played', () {
    final scales = exercise('tech.scales', ExerciseKind.playNote);
    final plan = planDailySession(
      instrument: Instrument.guitar,
      exercises: [noteCatch, scales],
      attempts: [answer('ear.note-catch', isCorrect: false)],
    );
    expect(plan.last.exercise!.id, 'tech.scales');
  });

  test('only the last 20 answers count; ties go to the oldest', () {
    final scales = exercise('tech.scales', ExerciseKind.playNote);
    final plan = planDailySession(
      instrument: Instrument.guitar,
      exercises: [noteCatch, scales],
      attempts: [
        // Old mistakes on note-catch, then 20 right answers.
        for (var i = 0; i < 5; i++)
          answer('ear.note-catch', isCorrect: false, atMs: i),
        for (var i = 0; i < 20; i++)
          answer('ear.note-catch', isCorrect: true, atMs: 100 + i),
        answer('tech.scales', isCorrect: true, atMs: 50),
      ],
    );
    // Both at 100 %: scales was played longer ago.
    expect(plan.last.exercise!.id, 'tech.scales');
  });

  test('short games keep their own question count', () {
    final short = exercise(
      'ear.short',
      ExerciseKind.chooseAnswer,
      questionCount: 4,
    );
    final plan = planDailySession(
      instrument: Instrument.piano,
      exercises: [short],
      attempts: const [],
    );
    expect(plan.single.exercise!.questionCount, 4);
  });
}
