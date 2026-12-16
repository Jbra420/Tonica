import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/lesson.dart';
import 'package:tonica/core/progress/lessons.dart';

Map<String, Object?> _json() => {
  'id': 'lesson.octave',
  'version': 1,
  'titleKey': 't',
  'instruments': ['guitar', 'piano'],
  'cards': [
    {
      'textKey': 'c1',
      'exampleMidis': [57, 69],
      'isExampleChord': true,
    },
    {'textKey': 'c2'},
  ],
  'question': {
    'promptKey': 'q',
    'optionKeys': ['a', 'b'],
    'correctOptionKey': 'a',
  },
};

void main() {
  group('Lesson', () {
    test('round-trips through JSON and lists its text keys', () {
      final lesson = Lesson.fromJson(_json());
      expect(lesson.cards.first.hasExample, isTrue);
      expect(lesson.cards.first.isExampleChord, isTrue);
      expect(lesson.cards.last.hasExample, isFalse);
      expect(lesson.textKeys, ['t', 'c1', 'c2', 'q', 'a', 'b']);
      expect(lesson.toJson(), _json());
    });

    test('rejects bad files', () {
      expect(
        () => Lesson.fromJson({..._json(), 'id': 'ear.octave'}),
        throwsFormatException,
      );
      expect(
        () => Lesson.fromJson({..._json(), 'cards': <Object>[]}),
        throwsFormatException,
      );
      expect(
        () => Lesson.fromJson({
          ..._json(),
          'question': {
            'promptKey': 'q',
            'optionKeys': ['a', 'b'],
            'correctOptionKey': 'z',
          },
        }),
        throwsFormatException,
      );
      expect(
        () => Lesson.fromJson({
          ..._json(),
          'cards': [
            {
              'textKey': 'c1',
              'exampleMidis': [200],
            },
          ],
        }),
        throwsFormatException,
      );
    });
  });

  test('a lesson answer is saved as a chooseAnswer attempt', () {
    final lesson = Lesson.fromJson(_json());
    final right = lessonAttempt(
      lesson,
      instrument: Instrument.guitar,
      chosenOptionKey: 'a',
      responseTimeMs: 900,
      nowMs: 5000,
    );
    expect(right.exerciseId, 'lesson.octave');
    expect(right.kind, ExerciseKind.chooseAnswer);
    expect(right.isCorrect, isTrue);
    expect(right.correctOption, 'a');
    final wrong = lessonAttempt(
      lesson,
      instrument: Instrument.guitar,
      chosenOptionKey: 'b',
      responseTimeMs: 900,
      nowMs: 6000,
    );
    expect(wrong.isCorrect, isFalse);
    expect(wrong.chosenOption, 'b');
    expect(completedLessonIds([wrong]), isEmpty);
    expect(completedLessonIds([wrong, right]), {'lesson.octave'});
  });
}
