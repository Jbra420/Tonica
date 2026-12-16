// Loads every JSON file in content/ with its model from core/models.
// The Python tools in tools/ run this test after generating content.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:path/path.dart' as p;
import 'package:tonica/core/exercises/question.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/lesson.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/l10n_lookup.dart';

void main() {
  final arbKeys = (jsonDecode(
    File('lib/l10n/app_es.arb').readAsStringSync(),
  ) as Map<String, Object?>).keys.toSet();

  final exerciseFiles = Directory('content/exercises')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList();

  test('there are exercises to check', () {
    expect(exerciseFiles, isNotEmpty);
  });

  for (final file in exerciseFiles) {
    group(p.basename(file.path), () {
      final json = jsonDecode(file.readAsStringSync());
      late final ExerciseDefinition definition;

      setUpAll(() => definition = ExerciseDefinition.fromJson(json));

      test('parses and its id matches the file name', () {
        expect(p.basenameWithoutExtension(file.path), definition.id);
      });

      test('writes back the same JSON', () {
        expect(definition.toJson(), json);
      });

      test('every text key exists in app_es.arb', () {
        final keys = {
          definition.titleKey,
          definition.instructionsKey,
          ...definition.titleKeyByInstrument.values,
        };
        expect(keys.difference(arbKeys), isEmpty);
      });

      test('the app can show every text it names', () {
        final l10n = lookupAppLocalizations(const Locale('es'));
        final keys = [
          definition.titleKey,
          definition.instructionsKey,
          ...definition.titleKeyByInstrument.values,
          if (definition.params case ChooseAnswerParams(:final questionType))
            ...switch (questionType) {
              ChooseAnswerQuestionType.pitchDirection => pitchDirectionOptions,
              ChooseAnswerQuestionType.chordQuality => chordQualityOptions,
            }.map(optionKey),
        ];
        for (final key in keys) {
          expect(textForKey(l10n, key), isNot(key), reason: key);
        }
      });
    });
  }

  final lessonFiles = Directory('content/lessons')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList();

  test('there are lessons to check', () {
    expect(lessonFiles, isNotEmpty);
  });

  for (final file in lessonFiles) {
    group(p.basename(file.path), () {
      final json = jsonDecode(file.readAsStringSync());
      late final Lesson lesson;

      setUpAll(() => lesson = Lesson.fromJson(json));

      test('parses and its id matches the file name', () {
        expect(p.basenameWithoutExtension(file.path), lesson.id);
      });

      test('writes back the same JSON', () {
        expect(lesson.toJson(), json);
      });

      test('the app can show every text it names', () {
        final l10n = lookupAppLocalizations(const Locale('es'));
        expect(lesson.textKeys.toSet().difference(arbKeys), isEmpty);
        for (final key in lesson.textKeys) {
          expect(textForKey(l10n, key), isNot(key), reason: key);
        }
      });
    });
  }
}
