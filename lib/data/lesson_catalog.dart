import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:tonica/core/models/lesson.dart';

/// Reads the lessons bundled from `content/lessons/` (RF-14). Same idea
/// as `ExerciseCatalog`; two loaders are not yet worth an abstraction
/// (rule of three).
class LessonCatalog {
  LessonCatalog({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<List<Lesson>>? _all;

  static const _folder = 'content/lessons/';

  Future<List<Lesson>> all() => _all ??= () async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final paths =
        manifest
            .listAssets()
            .where((path) => path.startsWith(_folder) && path.endsWith('.json'))
            .toList()
          ..sort();
    return [
      for (final path in paths)
        Lesson.fromJson(jsonDecode(await _bundle.loadString(path))),
    ];
  }();

  Future<Lesson?> byId(String id) async {
    for (final lesson in await all()) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }
}
