import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:aurenmax/features/wellbeing/presentation/wellbeing_screen.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _screen(AppDatabase db, {Locale? locale}) => ProviderScope(
  overrides: [appDatabaseProvider.overrideWith((ref) async => db)],
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const WellbeingScreen(),
  ),
);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('resources render offline with emergency and support guidance', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(db));
    await tester.pumpAndSettle();

    expect(find.text('Wellbeing support'), findsOneWidget);
    expect(find.text('If it is an emergency'), findsOneWidget);
    expect(find.text('Professional support'), findsOneWidget);
    expect(find.text('Food and body image'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('does not send this information anywhere'),
      200,
    );
    expect(
      find.textContaining('does not send this information anywhere'),
      findsOneWidget,
    );
  });

  testWidgets('Arabic resources keep right-to-left direction', (tester) async {
    await tester.pumpWidget(_screen(db, locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('الدعم والرفاهية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الدعم والرفاهية'))),
      TextDirection.rtl,
    );
  });

  testWidgets('deleting wellbeing history keeps scans and chats', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final now = DateTime.utc(2026, 12, 6, 12);
    await tester.runAsync(() async {
      await db.wellbeingDao.ensureOpen(
        kind: WellbeingFlagKind.distress.storageKey,
        severity: 2,
        at: now,
      );
      await db.settingsDao.setValue(
        scanAttemptsSettingKey,
        encodeScanAttempts([now]),
      );
      await db.settingsDao.setValue('last_saved_face_scan', '$now');
      await db.chatDao.add(
        role: 'user',
        content: 'Local conversation',
        at: now,
      );
      await db
          .into(db.faceScans)
          .insert(
            FaceScansCompanion.insert(
              id: 'local-scan',
              takenAt: now,
              geometry: '{}',
            ),
          );
    });

    await tester.pumpWidget(_screen(db));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete wellbeing history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete wellbeing history'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.text('Wellbeing history deleted.'), findsOneWidget);
    await tester.runAsync(() async {
      expect(await db.wellbeingDao.open(), isEmpty);
      expect(await db.wellbeingDao.watchOpen().first, isEmpty);
      expect(await db.settingsDao.getValue(scanAttemptsSettingKey), isNull);
      // The scan cooldown is not a wellbeing record and must survive.
      expect(await db.settingsDao.getValue('last_saved_face_scan'), isNotNull);
      expect(
        (await db.chatDao.latest(10)).single.content,
        'Local conversation',
      );
      expect((await db.select(db.faceScans).get()).single.id, 'local-scan');
    });
  });

  testWidgets('the stored history is already empty for a fresh install', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(db));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      expect(await db.wellbeingDao.open(), isEmpty);
    });
  });
}
