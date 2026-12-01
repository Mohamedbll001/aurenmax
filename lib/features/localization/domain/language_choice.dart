/// Pure Dart: which languages the app offers and how the choice is stored.
library;

/// Languages with a full translation. This is also the picker order.
const supportedLanguageCodes = ['en', 'fr', 'ar', 'es'];

/// Shown in their own language, so everyone can find theirs.
const languageNames = {
  'en': 'English',
  'fr': 'Français',
  'ar': 'العربية',
  'es': 'Español',
};

/// Key in app_settings. No row means "follow the phone's language".
const languageSettingKey = 'language';

/// Null means follow the phone. Unknown or broken values also mean null.
String? parseLanguageChoice(String? stored) =>
    supportedLanguageCodes.contains(stored) ? stored : null;
