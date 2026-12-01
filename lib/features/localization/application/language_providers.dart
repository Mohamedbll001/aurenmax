import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../domain/language_choice.dart';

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

Future<void> saveLanguageChoice(AppDatabase db, String? code) async {
  if (code == null) {
    await db.settingsDao.deleteValue(languageSettingKey);
  } else {
    await db.settingsDao.setValue(languageSettingKey, code);
  }
}
