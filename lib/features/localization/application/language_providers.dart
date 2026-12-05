import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/language_choice.dart';
import 'locale_resolution.dart';

/// The saved language code, or null to follow the phone.
final languageChoiceProvider = StreamProvider<String?>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.settingsDao.watchValue(languageSettingKey).map(parseLanguageChoice);
});

/// What MaterialApp needs. Null means follow the phone.
final appLocaleProvider = Provider<Locale?>((ref) {
  final code = ref.watch(languageChoiceProvider).valueOrNull;
  return code == null ? null : Locale(code);
});

final _deviceLocaleProvider = StreamProvider<Locale>((ref) async* {
  final binding = WidgetsBinding.instance;
  final observer = _DeviceLocaleObserver();
  binding.addObserver(observer);
  ref.onDispose(() {
    binding.removeObserver(observer);
    observer.locales.close();
  });
  yield binding.platformDispatcher.locale;
  yield* observer.locales.stream;
});

/// Resolves copy for services that run outside the widget tree.
final appMessagesProvider = Provider<AppLocalizations>((ref) {
  final override = ref.watch(appLocaleProvider);
  final locale =
      override ??
      ref.watch(_deviceLocaleProvider).valueOrNull ??
      WidgetsBinding.instance.platformDispatcher.locale;
  return lookupAppLocalizations(
    resolveAppLocale(locale, AppLocalizations.supportedLocales),
  );
});

class _DeviceLocaleObserver with WidgetsBindingObserver {
  final locales = StreamController<Locale>();

  @override
  void didChangeLocales(List<Locale>? locales) {
    this.locales.add(locales?.firstOrNull ?? const Locale('en'));
  }
}

Future<void> saveLanguageChoice(AppDatabase db, String? code) async {
  if (code == null) {
    await db.settingsDao.deleteValue(languageSettingKey);
  } else {
    await db.settingsDao.setValue(languageSettingKey, code);
  }
}
