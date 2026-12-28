// Enforces the layer and portability import rules from AGENTS.md
// ("Architecture") that no lint can express.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// One `import`/`export` directive: `file` is the posix path of the source
/// file under `lib/`, `uri` the URI as written, `target` the URI resolved to
/// a `lib/...` path for package-local imports, or `uri` itself otherwise.
typedef Directive = ({String file, String uri, String target});

final _directive = RegExp(r'^\s*(?:import|export)\s+([^;]+);', multiLine: true);
final _quoted = RegExp(r'''['"]([^'"]+)['"]''');

List<Directive> _scanLib() {
  final result = <Directive>[];
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => p.posix.joinAll(p.split(f.path)))
      .where((f) => f.endsWith('.dart'))
      .where((f) => !f.endsWith('.g.dart') && !f.endsWith('.freezed.dart'))
      .where((f) => !p.posix.isWithin('lib/l10n', f));
  for (final file in files) {
    final source = File(file).readAsStringSync();
    for (final match in _directive.allMatches(source)) {
      // Every quoted URI, so conditional imports (`if (dart.library.io)`)
      // are checked too.
      for (final q in _quoted.allMatches(match.group(1)!)) {
        final uri = q.group(1)!;
        final String target;
        if (uri.startsWith('package:my_vehicles/')) {
          target = 'lib/${uri.substring('package:my_vehicles/'.length)}';
        } else if (!uri.contains(':')) {
          target = p.posix.normalize(p.posix.join(p.posix.dirname(file), uri));
        } else {
          target = uri;
        }
        result.add((file: file, uri: uri, target: target));
      }
    }
  }
  return result;
}

bool _under(String dir, String path) => p.posix.isWithin(dir, path);

/// Fails listing every directive from a file accepted by [inScope] whose
/// resolved target matches [forbidden].
void _expectNone(
  String rule, {
  required bool Function(String file) inScope,
  required bool Function(String target) forbidden,
}) {
  final offending = [
    for (final d in _scanLib())
      if (inScope(d.file) && forbidden(d.target)) "${d.file}: '${d.uri}'",
  ];
  expect(
    offending,
    isEmpty,
    reason: '$rule\nOffending directives:\n  ${offending.join('\n  ')}',
  );
}

void main() {
  group('architecture import rules', () {
    test('no file imports flutter material/cupertino (use material_ui)', () {
      _expectNone(
        'Import Material from package:material_ui/material_ui.dart, '
        'never package:flutter/material.dart or cupertino.dart.',
        inScope: (_) => true,
        forbidden: (t) =>
            t == 'package:flutter/material.dart' ||
            t == 'package:flutter/cupertino.dart',
      );
    });

    test('lib/domain is pure Dart and imports no data/ui layer', () {
      _expectNone(
        'lib/domain must not import package:flutter/, dart:io, lib/data or '
        'lib/ui; only lib/domain/use_cases may import repository interfaces '
        '(lib/data/repositories, not their *_local.dart implementations).',
        inScope: (f) => _under('lib/domain', f),
        forbidden: (t) =>
            t.startsWith('package:flutter/') ||
            t == 'dart:io' ||
            _under('lib/ui', t),
      );
      _expectNone(
        'Only lib/domain/use_cases may import lib/data.',
        inScope: (f) =>
            _under('lib/domain', f) && !_under('lib/domain/use_cases', f),
        forbidden: (t) => _under('lib/data', t),
      );
    });

    test('use cases import only repository interfaces from lib/data', () {
      _expectNone(
        'lib/domain/use_cases may import lib/data/repositories interfaces '
        'only: never *_local.dart implementations or lib/data/services.',
        inScope: (f) => _under('lib/domain/use_cases', f),
        forbidden: (t) =>
            _under('lib/data', t) &&
            (!_under('lib/data/repositories', t) || t.endsWith('_local.dart')),
      );
    });

    test('lib/ui never imports dart:io', () {
      _expectNone(
        'lib/ui must not import dart:io (put platform code behind a service '
        'interface in lib/data/services).',
        inScope: (f) => _under('lib/ui', f),
        forbidden: (t) => t == 'dart:io',
      );
    });

    test('lib/data never imports lib/ui', () {
      _expectNone(
        'lib/data must not import lib/ui.',
        inScope: (f) => _under('lib/data', f),
        forbidden: (t) => _under('lib/ui', t),
      );
    });

    test('views never import lib/data/services (go through the ViewModel)', () {
      _expectNone(
        'Views (lib/ui/**/views/**) must not import lib/data/services; they '
        'reach data only through their ViewModel.',
        inScope: (f) =>
            _under('lib/ui', f) && p.posix.split(f).contains('views'),
        forbidden: (t) => _under('lib/data/services', t),
      );
    });

    test('only main.dart imports the router; data/domain skip routing', () {
      _expectNone(
        'lib/routing/router.dart is imported only by lib/main.dart; views '
        'navigate with the lib/routing/routes.dart constants.',
        inScope: (f) => f != 'lib/main.dart',
        forbidden: (t) => t == 'lib/routing/router.dart',
      );
      _expectNone(
        'lib/data and lib/domain must not import lib/routing.',
        inScope: (f) => _under('lib/data', f) || _under('lib/domain', f),
        forbidden: (t) => _under('lib/routing', t),
      );
    });

    test('lib/utils imports nothing from data, domain or ui', () {
      _expectNone(
        'lib/utils must not import lib/data, lib/domain or lib/ui.',
        inScope: (f) => _under('lib/utils', f),
        forbidden: (t) =>
            _under('lib/data', t) ||
            _under('lib/domain', t) ||
            _under('lib/ui', t),
      );
    });
  });
}
