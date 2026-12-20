import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String path) {
  final raw = File(path).readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

Set<String> _messageKeys(Map<String, dynamic> arb) {
  return arb.keys.where((key) => !key.startsWith('@')).toSet();
}

void main() {
  final en = _load('lib/l10n/app_en.arb');
  final my = _load('lib/l10n/app_my.arb');

  test('English and Myanmar ARB files define the same messages', () {
    final enKeys = _messageKeys(en);
    final myKeys = _messageKeys(my);

    expect(
      myKeys.difference(enKeys),
      isEmpty,
      reason: 'Myanmar-only keys: ${myKeys.difference(enKeys)}',
    );
    expect(
      enKeys.difference(myKeys),
      isEmpty,
      reason: 'Missing Myanmar keys: ${enKeys.difference(myKeys)}',
    );
  });

  test('every message has a non-empty translation', () {
    for (final locale in {'en': en, 'my': my}.entries) {
      for (final key in _messageKeys(locale.value)) {
        final value = locale.value[key];
        expect(
          value,
          isA<String>().having((text) => text.trim(), 'text', isNotEmpty),
          reason: '${locale.key}/$key is empty',
        );
      }
    }
  });

  test('plural messages keep their placeholder metadata', () {
    for (final key in ['recordCount', 'matchCountValue', 'wrongPinRemaining']) {
      expect(en['@$key'], isNotNull, reason: 'en metadata missing for $key');
      expect(my['@$key'], isNotNull, reason: 'my metadata missing for $key');
    }
  });
}
