import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:tonica/core/models/exercise_definition.dart';

/// Reads the exercises bundled from `content/exercises/` (see pubspec
/// assets). Loaded once and kept: the files never change at runtime.
class ExerciseCatalog {
  ExerciseCatalog({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<List<ExerciseDefinition>>? _all;

  static const _folder = 'content/exercises/';

  Future<List<ExerciseDefinition>> all() => _all ??= () async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final paths =
        manifest
            .listAssets()
            .where((path) => path.startsWith(_folder) && path.endsWith('.json'))
            .toList()
          ..sort();
    return [
      for (final path in paths)
        ExerciseDefinition.fromJson(jsonDecode(await _bundle.loadString(path))),
    ];
  }();

  Future<ExerciseDefinition?> byId(String id) async {
    for (final definition in await all()) {
      if (definition.id == id) return definition;
    }
    return null;
  }
}
