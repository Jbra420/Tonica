// Enforces the layer rules of CLAUDE.md by reading every `import` in lib/.
//
// Each folder of lib/ is a layer. A file may only import the layers listed
// for its own layer in [allowedImports]. `main.dart` is the composition
// root: it wires everything together and may import any layer.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Layer → layers its files may import (besides itself and `dart:`).
const allowedImports = <String, Set<String>>{
  'core': {},
  'data': {'core'},
  'platform': {'core'},
  'ui': {'core', 'l10n'},
  'instruments': {'core', 'ui', 'l10n'},
  'features': {'core', 'data', 'platform', 'instruments', 'ui', 'l10n'},
  'app': {'core', 'features', 'ui', 'l10n'},
  'l10n': {},
};

/// Packages that `core` may not use: only Dart itself is allowed there.
bool isExternalPackage(String uri) =>
    uri.startsWith('package:') && !uri.startsWith('package:tonica/');

final importPattern = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// The layer (first folder under lib/) of a path relative to lib/.
String? layerOf(String libRelativePath) {
  final parts = p.split(libRelativePath);
  return parts.length > 1 ? parts.first : null;
}

/// Resolves an import to a path relative to lib/, or null when it points
/// outside the app (dart:, other packages).
String? resolveToLib(String importUri, String fromLibRelativePath) {
  if (importUri.startsWith('package:tonica/')) {
    return importUri.substring('package:tonica/'.length);
  }
  if (importUri.contains(':')) return null;
  return p.normalize(p.join(p.dirname(fromLibRelativePath), importUri));
}

/// All rule violations in [files] (paths relative to lib/ → source).
List<String> findViolations(Map<String, String> files) {
  final violations = <String>[];
  for (final MapEntry(key: path, value: source) in files.entries) {
    final layer = layerOf(path);
    if (layer == null) continue; // main.dart: composition root.
    final allowed = allowedImports[layer];
    if (allowed == null) {
      violations.add('$path: unknown layer "$layer"; add it to the rules');
      continue;
    }
    for (final match in importPattern.allMatches(source)) {
      final uri = match.group(1)!;
      if (layer == 'core' && isExternalPackage(uri)) {
        violations.add('$path: core must be pure Dart, imports $uri');
        continue;
      }
      final target = resolveToLib(uri, path);
      if (target == null) continue;
      final targetLayer = layerOf(target);
      if (targetLayer == null) {
        violations.add('$path: imports the composition root $uri');
        continue;
      }
      if (targetLayer == layer) {
        if (layer == 'features' && p.split(path)[1] != p.split(target)[1]) {
          violations.add('$path: a feature imports another feature ($uri)');
        }
        continue;
      }
      if (!allowed.contains(targetLayer)) {
        violations.add('$path: $layer may not import $targetLayer ($uri)');
      }
    }
  }
  return violations;
}

void main() {
  test('every file in lib/ respects the layer rules', () {
    final files = {
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          p.relative(file.path, from: 'lib'): file.readAsStringSync(),
    };
    expect(files, isNotEmpty);
    expect(findViolations(files), isEmpty);
  });

  group('the checker itself catches', () {
    test('core importing Flutter', () {
      final violations = findViolations({
        'core/music/pitch.dart': "import 'package:flutter/widgets.dart';",
      });
      expect(violations, hasLength(1));
    });

    test('a feature importing another feature', () {
      final violations = findViolations({
        'features/tuner/a.dart': "import '../home/home_screen.dart';",
      });
      expect(violations, hasLength(1));
    });

    test('app importing data', () {
      final violations = findViolations({
        'app/router.dart': "import 'package:tonica/data/database.dart';",
      });
      expect(violations, hasLength(1));
    });

    test('ui importing platform', () {
      final violations = findViolations({
        'ui/x.dart': "import 'package:tonica/platform/mic_input.dart';",
      });
      expect(violations, hasLength(1));
    });

    test('nothing when a feature imports core and its own files', () {
      final violations = findViolations({
        'features/tuner/a.dart':
            "import 'package:tonica/core/audio/note_bus.dart';\n"
            "import 'b.dart';",
      });
      expect(violations, isEmpty);
    });
  });
}
