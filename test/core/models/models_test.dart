import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/models/profile.dart';

Map<String, Object?> _playNoteJson() => {
  'id': 'ear.note-catch',
  'version': 1,
  'kind': 'playNote',
  'titleKey': 'a',
  'instructionsKey': 'b',
  'instruments': ['guitar', 'piano'],
  'questionCount': 4,
  'stimulus': 'sound',
  'noteRanges': {
    'guitar': {'lowMidi': 40, 'highMidi': 64},
    'piano': {'lowMidi': 60, 'highMidi': 72},
  },
  'isOctaveIgnored': true,
  'toleranceCents': 40.0,
};

void main() {
  group('NoteEvent', () {
    test('round-trips through JSON', () {
      const event = NoteEvent(
        midi: 60,
        offsetCents: -3.5,
        confidence: 0.9,
        source: NoteSource.mic,
        timestampMs: 1000,
      );
      final copy = NoteEvent.fromJson(event.toJson());
      expect(copy.toJson(), event.toJson());
    });

    test('rejects a MIDI number out of range', () {
      expect(
        () => NoteEvent.fromJson({
          'midi': 128,
          'offsetCents': 0,
          'confidence': 1,
          'source': 'midi',
          'timestampMs': 0,
        }),
        throwsFormatException,
      );
    });
  });

  group('Profile', () {
    test('round-trips through JSON, with and without noise floor', () {
      const profile = Profile(
        instrument: Instrument.piano,
        level: SkillLevel.beginner,
        createdAtMs: 5,
      );
      expect(Profile.fromJson(profile.toJson()).toJson(), profile.toJson());
      final calibrated = profile.copyWith(noiseFloorDb: -52);
      expect(Profile.fromJson(calibrated.toJson()).noiseFloorDb, -52);
    });

    test('rejects an unknown instrument', () {
      expect(
        () => Profile.fromJson({
          'instrument': 'violin',
          'level': 'beginner',
          'createdAtMs': 0,
        }),
        throwsFormatException,
      );
    });
  });

  group('Attempt', () {
    test('round-trips through JSON', () {
      const attempt = Attempt(
        id: 3,
        exerciseId: 'ear.note-catch',
        kind: ExerciseKind.playNote,
        instrument: Instrument.guitar,
        isCorrect: true,
        responseTimeMs: 820,
        createdAtMs: 99,
        source: NoteSource.mic,
        expectedMidi: 45,
        receivedMidi: 57,
        offsetCents: 12.5,
      );
      expect(Attempt.fromJson(attempt.toJson()).toJson(), attempt.toJson());
    });
  });

  group('ExerciseDefinition', () {
    test('reads a playNote exercise', () {
      final definition = ExerciseDefinition.fromJson(_playNoteJson());
      expect(definition.kind, ExerciseKind.playNote);
      final params = definition.params as PlayNoteParams;
      expect(params.noteRanges[Instrument.piano]!.lowMidi, 60);
      expect(definition.toJson(), _playNoteJson());
    });

    test('reads playSequence and playChord exercises', () {
      final sequence = ExerciseDefinition.fromJson(
        {
          ..._playNoteJson()..remove('isOctaveIgnored'),
          'id': 'tech.scale-run',
          'kind': 'playSequence',
          'sequenceLength': 4,
        }..remove('toleranceCents'),
      );
      expect(sequence.kind, ExerciseKind.playSequence);

      final chord = ExerciseDefinition.fromJson({
        'id': 'chords.first-chords',
        'version': 1,
        'kind': 'playChord',
        'titleKey': 'a',
        'instructionsKey': 'b',
        'instruments': ['guitar'],
        'questionCount': 3,
        'chords': ['C', 'G', 'Am'],
      });
      expect((chord.params as PlayChordParams).chords, ['C', 'G', 'Am']);
      expect(
        ExerciseDefinition.fromJson(chord.toJson()).toJson(),
        chord.toJson(),
      );
    });

    test('uses the per-instrument title when there is one', () {
      final definition = ExerciseDefinition.fromJson({
        ..._playNoteJson(),
        'titleKeyByInstrument': {'piano': 'findKey'},
      });
      expect(definition.titleKeyFor(Instrument.piano), 'findKey');
      expect(definition.titleKeyFor(Instrument.guitar), 'a');
    });

    test('reads a chord-quality exercise with lives', () {
      final json = {
        'id': 'ear.chord-quality',
        'version': 1,
        'kind': 'chooseAnswer',
        'titleKey': 't',
        'instructionsKey': 'i',
        'instruments': ['piano'],
        'questionCount': 10,
        'lives': 3,
        'questionType': 'chordQuality',
        'range': {'lowMidi': 48, 'highMidi': 60},
      };
      final definition = ExerciseDefinition.fromJson(json);
      expect(definition.lives, 3);
      expect(definition.withQuestionCount(6).lives, 3);
      expect(
        (definition.params as ChooseAnswerParams).questionType,
        ChooseAnswerQuestionType.chordQuality,
      );
      expect(definition.toJson(), json);
      expect(
        () => ExerciseDefinition.fromJson({...json, 'lives': 0}),
        throwsFormatException,
      );
    });

    test('a playNote exercise can ask to hold the note', () {
      final hold = ExerciseDefinition.fromJson({
        ..._playNoteJson(),
        'holdMs': 3000,
      });
      expect((hold.params as PlayNoteParams).isHold, isTrue);
      expect(hold.toJson()['holdMs'], 3000);
      expect(
        (ExerciseDefinition.fromJson(_playNoteJson()).params as PlayNoteParams)
            .isHold,
        isFalse,
      );
      expect(
        () => ExerciseDefinition.fromJson({..._playNoteJson(), 'holdMs': 100}),
        throwsFormatException,
      );
    });

    test('rejects bad files with a clear path', () {
      Matcher failsWith(String text) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(text),
        ),
      );
      expect(
        () => ExerciseDefinition.fromJson({..._playNoteJson(), 'id': 'Bad Id'}),
        failsWith('exercise.id'),
      );
      expect(
        () => ExerciseDefinition.fromJson({
          ..._playNoteJson(),
          'noteRanges': {
            'guitar': {'lowMidi': 40, 'highMidi': 64},
          },
        }),
        failsWith('noteRanges.piano'),
      );
      expect(
        () => ExerciseDefinition.fromJson({
          ..._playNoteJson(),
          'noteRanges': {
            'guitar': {'lowMidi': 64, 'highMidi': 40},
            'piano': {'lowMidi': 60, 'highMidi': 72},
          },
        }),
        failsWith('lowMidi > highMidi'),
      );
      expect(
        () =>
            ExerciseDefinition.fromJson({..._playNoteJson(), 'kind': 'dance'}),
        failsWith('exercise.kind'),
      );
      expect(
        () => ExerciseDefinition.fromJson({
          ..._playNoteJson(),
          'toleranceCents': 80,
        }),
        failsWith('toleranceCents'),
      );
    });
  });
}
