// Every locale map must provide exactly the English keys, with matching
// {0}/{1}/... placeholders, and every supported code must resolve to a
// native name. Regression gate so a new locale can't ship half-translated.
import 'package:citizenship_test/core/l10n/strings.dart';
import 'package:citizenship_test/core/l10n/strings_ar.dart';
import 'package:citizenship_test/core/l10n/strings_en.dart';
import 'package:citizenship_test/core/l10n/strings_es.dart';
import 'package:citizenship_test/core/l10n/strings_hi.dart';
import 'package:citizenship_test/core/l10n/strings_ko.dart';
import 'package:citizenship_test/core/l10n/strings_tl.dart';
import 'package:citizenship_test/core/l10n/strings_vi.dart';
import 'package:citizenship_test/core/l10n/strings_zh.dart';
import 'package:citizenship_test/core/l10n/strings_zh_hant.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final maps = <String, Map<String, String>>{
    'en': stringsEn,
    'ar': stringsAr,
    'es': stringsEs,
    'zh': stringsZh,
    'zh-Hant': stringsZhHant,
    'vi': stringsVi,
    'tl': stringsTl,
    'hi': stringsHi,
    'ko': stringsKo,
  };

  test('supported codes match the shipped locale maps', () {
    expect(S.supportedCodes.toSet(), maps.keys.toSet());
    for (final code in S.supportedCodes) {
      expect(S.languageNames[code], isNotNull, reason: 'name for $code');
      expect(S.languageNames[code]!.isNotEmpty, isTrue);
    }
  });

  for (final entry in maps.entries) {
    if (entry.key == 'en') continue;
    test('${entry.key}: same keys and placeholders as English', () {
      final missing = stringsEn.keys.toSet().difference(entry.value.keys.toSet());
      final extra = entry.value.keys.toSet().difference(stringsEn.keys.toSet());
      expect(missing, isEmpty, reason: 'missing keys');
      expect(extra, isEmpty, reason: 'extra keys');
      for (final k in stringsEn.keys) {
        final enPh = RegExp(r'\{\d\}')
            .allMatches(stringsEn[k]!)
            .map((m) => m.group(0))
            .toSet();
        final loPh = RegExp(r'\{\d\}')
            .allMatches(entry.value[k]!)
            .map((m) => m.group(0))
            .toSet();
        expect(loPh, enPh, reason: 'placeholder mismatch on $k');
        if (stringsEn[k]!.trim().isNotEmpty) {
          expect(entry.value[k]!.trim(), isNotEmpty, reason: 'empty value $k');
        }
      }
    });
  }
}
