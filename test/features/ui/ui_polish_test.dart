import 'dart:typed_data';

import 'package:aurenmax/app/theme/app_theme.dart';
import 'package:aurenmax/app/ui/app_components.dart';
import 'package:aurenmax/features/commercial/presentation/premium_preview_screen.dart';
import 'package:aurenmax/features/scan/application/scan_providers.dart';
import 'package:aurenmax/features/scan/data/scan_repository.dart';
import 'package:aurenmax/features/scan/domain/face_geometry.dart';
import 'package:aurenmax/features/scan/domain/scan_capture.dart';
import 'package:aurenmax/features/scan/presentation/saved_scan_screen.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

class _Camera implements FaceCapture {
  @override
  Future<CameraAccess> requestCamera() async => CameraAccess.granted;

  @override
  Future<CaptureResult> capture(int view, CaptureAngle angle) async =>
      throw UnimplementedError();

  @override
  Future<void> secureWindow(bool secure) async {}
}

class _Vault implements ScanPhotoVault {
  @override
  Future<Uint8List?> read(String id, CaptureAngle angle) async => null;

  @override
  Future<void> erase(String id) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> store(String id, Uint8List front, Uint8List side) async {}
}

void main() {
  testWidgets('Today keeps its hierarchy at 320px with large text', (
    tester,
  ) async {
    await pumpAurenMax(tester, onboarded: true);
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('0 day streak'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Daily plan'), 220);
    expect(find.text('Daily plan'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });

  testWidgets('Progress shows score, rank and challenge progress', (
    tester,
  ) async {
    await pumpAurenMax(tester, onboarded: true);
    await tester.tap(find.text('Progress'));
    await settle(tester);

    expect(find.text('Auren Score'), findsOneWidget);
    expect(find.text('Bronze'), findsOneWidget);
    expect(find.text('Daily challenge'), findsOneWidget);
    expect(find.text('Weekly challenge'), findsOneWidget);
    expect(find.text('Monthly season'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsAtLeastNWidgets(3));
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });

  testWidgets('Premium preview stays honest and readable in narrow RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = lookupAppLocalizations(const Locale('ar'));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PremiumPreviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.premiumPreviewNote), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(l10n.premiumPreviewNote))),
      TextDirection.rtl,
    );
    await tester.scrollUntilVisible(find.text(l10n.premiumCurrent), 200);
    expect(find.text(l10n.premiumCurrent), findsOneWidget);

    await tester.scrollUntilVisible(find.text(l10n.premiumBack), 200);
    expect(find.widgetWithText(FilledButton, l10n.premiumBack), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a saved scan report holds at 320 RTL with 160% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = lookupAppLocalizations(const Locale('ar'));
    const geometry = FaceGeometry(
      lengthToWidth: 1.5,
      eyeSpacing: .44,
      sideDifference: .02,
      shape: FaceShape.oval,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          savedScansProvider.overrideWith(
            (ref) => Stream.value([
              SavedScan('scan-1', DateTime.utc(2026, 12, 6), geometry),
            ]),
          ),
          faceCaptureProvider.overrideWithValue(_Camera()),
          scanPhotoVaultProvider.overrideWithValue(_Vault()),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SavedScanScreen(id: 'scan-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.faceShapeOval), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(l10n.faceShapeOval))),
      TextDirection.rtl,
    );
    await tester.ensureVisible(find.text(l10n.appearanceGeometry));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.appearanceGeometry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.appearanceHeightRatio), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
