import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_tambayan_finder/app/app_copy.dart';

void main() {
  test('literal copy keys used in lib resolve in both languages', () {
    final literalKey = RegExp(r"\.get\('([a-z0-9_]+)'\)");
    final used = <String>{};
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final match in literalKey.allMatches(entity.readAsStringSync())) {
        used.add(match.group(1)!);
      }
    }

    expect(used, isNotEmpty);
    for (final language in AppLanguage.values) {
      final copy = AppCopy(language);
      final missing = used.where((key) => copy.get(key) == key).toList()..sort();
      expect(
        missing,
        isEmpty,
        reason: 'Missing $language copy for: ${missing.join(', ')}',
      );
    }
  });
}
