import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

/// Message keys (no `@@locale`, no `@key` metadata).
Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

final _placeholder = RegExp(r'\{(\w+)\}');

Set<String> _placeholders(String message) =>
    _placeholder.allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  final it = _readArb('it');
  final en = _readArb('en');

  test('locales are declared', () {
    expect(it['@@locale'], 'it');
    expect(en['@@locale'], 'en');
  });

  test('both ARBs have the same keys', () {
    expect(_keys(en), _keys(it));
    expect(_keys(it), hasLength(212));
  });

  test('every key has the same placeholders in both ARBs', () {
    for (final key in _keys(it)) {
      expect(
        _placeholders(en[key] as String),
        _placeholders(it[key] as String),
        reason: key,
      );
    }
  });

  test('template metadata declares exactly the placeholders used', () {
    for (final key in _keys(it)) {
      final used = _placeholders(it[key] as String);
      final meta = it['@$key'] as Map<String, dynamic>?;
      final declared =
          (meta?['placeholders'] as Map<String, dynamic>?)?.keys.toSet() ??
          <String>{};
      expect(declared, used, reason: key);
    }
  });

  test('no Android format specifiers are left', () {
    final specifier = RegExp(r'%(\d+\$)?[sdf]');
    for (final arb in [it, en]) {
      for (final key in _keys(arb)) {
        expect(arb[key], isNot(contains(specifier)), reason: key);
      }
    }
  });
}
