import 'package:aurenmax/features/localization/application/locale_resolution.dart';
import 'package:aurenmax/features/localization/domain/language_choice.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only supported codes are accepted', () {
    for (final code in supportedLanguageCodes) {
      expect(parseLanguageChoice(code), code);
    }
    expect(parseLanguageChoice(null), isNull);
    expect(parseLanguageChoice('system'), isNull);
    expect(parseLanguageChoice('de'), isNull);
    expect(parseLanguageChoice(''), isNull);
  });

  test('every language has a name', () {
    for (final code in supportedLanguageCodes) {
      expect(languageNames[code], isNotEmpty, reason: code);
    }
  });

  test('unsupported phone languages fall back to English', () {
    const supported = [Locale('ar'), Locale('en'), Locale('es'), Locale('fr')];
    expect(resolveAppLocale(const Locale('de'), supported), const Locale('en'));
    expect(resolveAppLocale(null, supported), const Locale('en'));
    expect(
      resolveAppLocale(const Locale('fr', 'CA'), supported),
      const Locale('fr'),
    );
    expect(
      resolveAppLocale(const Locale('ar', 'MA'), supported),
      const Locale('ar'),
    );
  });
}
