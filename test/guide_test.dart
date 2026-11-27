// The process guide ships 10 steps summarized from official USCIS pages;
// every step keeps its source link, and the fees note must carry the
// "check uscis.gov" caveat (content rule from the product owner).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final lang in ['en', 'ar', 'es', 'zh', 'vi', 'tl', 'hi']) {
    test('guide_$lang: 10 numbered steps with uscis.gov sources', () {
      final raw = jsonDecode(
          File('assets/data/guide_$lang.json').readAsStringSync());
      final steps = raw['steps'] as List;
      expect(steps.length, 10);
      expect([for (final s in steps) s['n']], List.generate(10, (i) => i + 1));
      for (final s in steps) {
        expect((s['title'] as String).trim(), isNotEmpty);
        expect((s['body'] as String).trim(), isNotEmpty);
        expect(s['source'] as String, startsWith('https://www.uscis.gov/'));
      }
      expect(raw['feesNote'] as String, contains('uscis.gov'));
      expect(raw['intro'] as String, contains('uscis.gov'));
    });
  }

  test('guide_en and guide_ar step titles differ (real translation)', () {
    final en = jsonDecode(File('assets/data/guide_en.json').readAsStringSync());
    final ar = jsonDecode(File('assets/data/guide_ar.json').readAsStringSync());
    for (var i = 0; i < 10; i++) {
      expect(en['steps'][i]['title'], isNot(ar['steps'][i]['title']),
          reason: 'step ${i + 1} untranslated');
    }
  });
}
