import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> m) =>
    m.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> _placeholders(Object? v) => v is String
    ? RegExp(r'\{(\w+)\}').allMatches(v).map((m) => m.group(1)!).toSet()
    : {};

void main() {
  final en = _load('en');

  for (final code in ['ar', 'es', 'fa', 'ru', 'zh']) {
    group('app_$code.arb', () {
      final other = _load(code);

      test('has exactly the English keys', () {
        expect(
          _keys(other).difference(_keys(en)),
          isEmpty,
          reason: 'extra keys',
        );
        expect(
          _keys(en).difference(_keys(other)),
          isEmpty,
          reason: 'missing keys',
        );
      });

      test('uses the same placeholders as English', () {
        for (final k in _keys(en)) {
          expect(_placeholders(other[k]), _placeholders(en[k]), reason: k);
        }
      });
    });
  }
}
