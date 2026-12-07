// Loads every JSON file in content/ with its model from core/models.
// The Python tools in tools/ run this test after generating content.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tonica/core/models/exercise_definition.dart';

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
    });
  }
}
