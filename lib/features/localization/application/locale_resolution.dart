import 'package:flutter/widgets.dart';

/// Picks the app language. A phone language we do not support gets English.
/// Without this, Flutter would fall back to the FIRST supported language,
/// which is alphabetical order (Arabic).
Locale resolveAppLocale(Locale? wanted, Iterable<Locale> supported) {
  if (wanted != null) {
    for (final locale in supported) {
      if (locale.languageCode == wanted.languageCode) return locale;
    }
  }
  return const Locale('en');
}
