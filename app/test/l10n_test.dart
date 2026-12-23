import 'package:farol/l10n/demo_translations.dart';
import 'package:farol/l10n/farol_strings.dart';
import 'package:farol/l10n/translations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('supports exactly the six project languages', () {
    expect(FarolStrings.supportedCodes, ['pt', 'en', 'fr', 'es', 'de', 'lb']);
    expect(uiTranslations.keys.toSet(), FarolStrings.supportedCodes.toSet());
    expect(demoTranslations.keys.toSet(), FarolStrings.supportedCodes.toSet());
  });

  test('UI translation keys and placeholders match across languages', () {
    final referenceKeys = uiTranslations['en']!.keys.toSet();
    final placeholder = RegExp(r'\{[a-zA-Z]+\}');

    for (final language in FarolStrings.supportedCodes) {
      final entries = uiTranslations[language]!;
      expect(entries.keys.toSet(), referenceKeys, reason: 'keys for $language');
      for (final entry in entries.entries) {
        expect(
          entry.value.trim().isNotEmpty,
          isTrue,
          reason: 'empty ${entry.key} for $language',
        );
        final expectedPlaceholders = placeholder
            .allMatches(uiTranslations['en']![entry.key]!)
            .map((match) => match.group(0))
            .toSet();
        final actualPlaceholders = placeholder
            .allMatches(entry.value)
            .map((match) => match.group(0))
            .toSet();
        expect(
          actualPlaceholders,
          expectedPlaceholders,
          reason: 'placeholders for ${entry.key} in $language',
        );
      }
    }
  });

  test('demo story keys match across languages', () {
    final referenceKeys = demoTranslations['en']!.keys.toSet();
    for (final language in FarolStrings.supportedCodes) {
      final entries = demoTranslations[language]!;
      expect(
        entries.keys.toSet(),
        referenceKeys,
        reason: 'demo keys for $language',
      );
      for (final entry in entries.entries) {
        expect(
          entry.value.trim().isNotEmpty,
          isTrue,
          reason: 'empty demo ${entry.key} for $language',
        );
      }
    }
  });

  test('formats dates, relative time and rates per language', () {
    final date = DateTime(2026, 12, 23, 15);
    expect(FarolStrings('pt').longDate(date), contains('23 de dezembro'));
    expect(FarolStrings('en').longDate(date), contains('23 December'));
    expect(FarolStrings('fr').longDate(date), contains('23 décembre'));
    expect(FarolStrings('es').longDate(date), contains('23 de diciembre'));
    expect(FarolStrings('de').longDate(date), contains('23. Dezember'));
    expect(FarolStrings('lb').longDate(date), contains('23. Dezember'));

    expect(
      FarolStrings(
        'fr',
      ).relativeTime(date.subtract(const Duration(hours: 2)), now: date),
      'il y a 2 h',
    );
    expect(FarolStrings('pt').formatRate(0.5), '0,5');
    expect(FarolStrings('en').formatRate(0.5), '0.5');
    expect(
      FarolStrings('en').greeting(DateTime(2026, 1, 1, 9)),
      'Good morning',
    );
    expect(
      FarolStrings('lb').greeting(DateTime(2026, 1, 1, 21)),
      'Gudden Owend',
    );
  });
}
