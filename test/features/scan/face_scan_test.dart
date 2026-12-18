import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_controller.dart'
    show clockProvider;
import 'package:aurenmax/features/progress/presentation/photo_timeline_screen.dart';
import 'package:aurenmax/features/scan/application/scan_providers.dart';
import 'package:aurenmax/features/scan/application/scan_routes.dart';
import 'package:aurenmax/features/scan/data/android_face_capture.dart';
import 'package:aurenmax/features/scan/data/scan_repository.dart';
import 'package:aurenmax/features/scan/domain/face_geometry.dart';
import 'package:aurenmax/features/scan/domain/scan_capture.dart';
import 'package:aurenmax/features/scan/presentation/saved_scan_screen.dart';
import 'package:aurenmax/features/scan/presentation/scan_camera_preview.dart';
import 'package:aurenmax/features/scan/presentation/scan_capture_screen.dart';
import 'package:aurenmax/features/scan/presentation/scan_screen.dart';
import 'package:aurenmax/features/wellbeing/application/wellbeing_providers.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_app.dart';

final _now = DateTime.utc(2026, 12, 6, 12);
const _geometry = FaceGeometry(
  lengthToWidth: 1.4,
  eyeSpacing: .42,
  sideDifference: .02,
  shape: FaceShape.oval,
);
final _photo = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAFElEQVR4nGPUl3RjgAEmBiSAmwMAHKkAlkdUaggAAAAASUVORK5CYII=',
);
final _front = AcceptedCapture(_photo, geometry: _geometry);
final _side = AcceptedCapture(_photo);

void main() {
  test(
    'geometry uses supplied landmarks and is invariant to image scale and roll',
    () {
      final outline = [
        for (var i = 0; i < 36; i++)
          Point(200 + 104 * cos(i * pi / 18), 250 + 140 * sin(i * pi / 18)),
      ];
      const eyes = [Point(159.0, 226.0), Point(241.0, 226.0)];
      final one = measureFace(outline, eyes)!;
      Point<double> rotate(Point<double> point) => Point(
        1.6 * (point.x * cos(.1) - point.y * sin(.1)) + 23,
        1.6 * (point.x * sin(.1) + point.y * cos(.1)) - 29,
      );
      final two = measureFace(
        outline.map(rotate).toList(),
        eyes.map(rotate).toList(),
      )!;
      expect(two.lengthToWidth, closeTo(one.lengthToWidth, 1e-9));
      expect(two.eyeSpacing, closeTo(one.eyeSpacing, 1e-9));
      expect(two.sideDifference, closeTo(0, 1e-9));
      expect(two.shape, one.shape);
      expect(measureFace(outline.take(20).toList(), eyes), isNull);
      expect(FaceGeometry.fromJson({'version': 2}), isNull);
    },
  );

  test(
    'adapter rejects missing landmarks and never invents front measurements',
    () {
      final jpeg = Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]);
      expect(
        decodeCapture({'photo': jpeg}, CaptureAngle.front),
        isA<RejectedCapture>().having(
          (value) => value.issue,
          'issue',
          ScanIssue.landmarks,
        ),
      );
      expect(
        decodeCapture({'photo': jpeg}, CaptureAngle.side),
        isA<AcceptedCapture>(),
      );
      expect(
        decodeCapture({'issue': 'dark', 'photo': jpeg}, CaptureAngle.side),
        isA<RejectedCapture>().having(
          (value) => value.issue,
          'issue',
          ScanIssue.dark,
        ),
      );
    },
  );

  test('three blocked scans in a day create one local check-in flag', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = ScanRepository(db, _Vault());
    expect(await repository.save(_front, _side, _now), ScanSaveResult.saved);

    expect(
      await repository.canSave(_now.add(const Duration(hours: 1))),
      isFalse,
    );
    expect(
      await repository.canSave(_now.add(const Duration(hours: 2))),
      isFalse,
    );
    expect(await db.wellbeingDao.open(), isEmpty);
    expect(
      await repository.canSave(_now.add(const Duration(hours: 3))),
      isFalse,
    );

    final flags = await db.wellbeingDao.open();
    expect(flags, hasLength(1));
    expect(flags.single.kind, WellbeingFlagKind.scanFrequency.storageKey);
    expect(
      decodeScanAttempts(await db.settingsDao.getValue(scanAttemptsSettingKey)),
      hasLength(scanAttemptThreshold),
    );
  });

  test('dismissing the pause requires three new blocked attempts', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = ScanRepository(db, _Vault());
    expect(await repository.save(_front, _side, _now), ScanSaveResult.saved);

    for (var hour = 1; hour <= 3; hour++) {
      expect(
        await repository.canSave(_now.add(Duration(hours: hour))),
        isFalse,
      );
    }
    expect(await db.wellbeingDao.open(), hasLength(1));

    await WellbeingActions(db).dismissScanCheckIn();
    expect(await db.wellbeingDao.open(), isEmpty);
    expect(await db.settingsDao.getValue(scanAttemptsSettingKey), isNull);

    expect(
      await repository.canSave(_now.add(const Duration(hours: 3, minutes: 1))),
      isFalse,
    );
    expect(await db.wellbeingDao.open(), isEmpty);
    expect(
      await repository.canSave(_now.add(const Duration(hours: 5))),
      isFalse,
    );
    expect(await db.wellbeingDao.open(), isEmpty);
    expect(
      await repository.canSave(_now.add(const Duration(hours: 6))),
      isFalse,
    );
    expect(await db.wellbeingDao.open(), hasLength(1));
  });

  test('dismissing the pause does not reset the 24-hour cooldown', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = ScanRepository(db, _Vault());
    expect(await repository.save(_front, _side, _now), ScanSaveResult.saved);

    await WellbeingActions(db).dismissScanCheckIn();
    expect(
      await repository.canSave(_now.add(const Duration(hours: 23))),
      isFalse,
    );
    expect(
      await repository.canSave(_now.add(const Duration(hours: 24))),
      isTrue,
    );
  });

  test(
    'only one scan is saved per day across concurrent calls and deletion',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final vault = _Vault();
      final repository = ScanRepository(db, vault);
      final outcomes = await Future.wait([
        repository.save(_front, _side, _now),
        repository.save(_front, _side, _now),
      ]);
      expect(outcomes, [ScanSaveResult.saved, ScanSaveResult.cooldown]);
      final summary = (await repository.watchHistory(1).first).items.single;
      final saved = (await repository.watchScan(summary.id).first)!;
      expect(saved.geometry?.shape, FaceShape.oval);
      expect(vault.entries[saved.id], hasLength(2));

      await repository.delete(saved.id);
      expect((await repository.watchHistory(1).first).items, isEmpty);
      expect(vault.entries, isEmpty);
      expect(
        await repository.canSave(_now.add(const Duration(hours: 23))),
        isFalse,
      );
      expect(
        await repository.canSave(_now.add(const Duration(hours: 24))),
        isTrue,
      );
    },
  );

  test('v6 upgrades without changing existing data and recovers an interrupted save', () async {
    final writer = NativeDatabase.memory(
      setup: (raw) {
        raw.execute(
          'CREATE TABLE app_settings (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
        );
        raw.execute("INSERT INTO app_settings VALUES ('language', 'ar')");
        raw.execute('PRAGMA user_version = 6');
      },
    );
    final db = AppDatabase(writer);
    addTearDown(db.close);
    expect(await db.settingsDao.getValue('language'), 'ar');
    final vault = _Vault();
    await db
        .into(db.faceScans)
        .insert(
          FaceScansCompanion.insert(
            id: 'interrupted',
            takenAt: _now,
            geometry: jsonEncode(_geometry.toJson()),
          ),
        );
    await vault.store('interrupted', _photo, _photo);
    final recovered = ScanRepository(db, vault);
    await recovered.recover();
    expect(await db.select(db.faceScans).get(), isEmpty);
    expect(vault.entries, isEmpty);
  });

  testWidgets('camera denial remains recoverable without creating a preview', (
    tester,
  ) async {
    final camera = _Camera(access: CameraAccess.denied);
    await _mount(tester, camera, _Vault());
    await tester.tap(find.byKey(const ValueKey('scan-permission')));
    await settle(tester);
    expect(
      find.text('Allow camera access in Android settings to take a scan.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('scan-capture')), findsNothing);
    await disposeApp(tester);
  });

  testWidgets(
    'shutter waits for streaming and retry keeps the accepted front photo',
    (tester) async {
      final events = StreamController<PreviewState>();
      addTearDown(events.close);
      final camera = _Camera(replies: [_front, _side])
        ..previews.add(events.stream);
      final vault = _Vault();
      await _mount(tester, camera, vault);
      await tester.tap(find.byKey(const ValueKey('scan-permission')));
      await settle(tester);
      final shutter = find.byKey(const ValueKey('scan-capture'));
      expect(tester.widget<FilledButton>(shutter).onPressed, isNull);
      events.add(PreviewState.streaming);
      await settle(tester);
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(find.text('Side-angle photo'), findsOneWidget);
      events.add(PreviewState.starting);
      await tester.pump();
      await tester.pump();
      expect(tester.widget<FilledButton>(shutter).onPressed, isNull);

      events.add(PreviewState.busy);
      await settle(tester);
      expect(find.textContaining('camera is in use'), findsOneWidget);
      expect(find.byType(_PreviewStub), findsNothing);
      expect(events.hasListener, isFalse);
      await tester.tap(find.text('Retry'));
      await settle(tester);
      expect(camera.secure, [true]);
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(camera.angles, [CaptureAngle.front, CaptureAngle.side]);
      expect(find.text('Review both photos'), findsOneWidget);
      expect(vault.entries, isEmpty);
      await disposeApp(tester);
      expect(camera.secure, [true, false]);
    },
  );

  testWidgets(
    'capture timeout retires the preview and retries only the side photo',
    (tester) async {
      final camera = _Camera(
        replies: [_front, const RejectedCapture(ScanIssue.timeout), _side],
      );
      final vault = _Vault();
      await _mount(tester, camera, vault);
      await tester.tap(find.byKey(const ValueKey('scan-permission')));
      await settle(tester);
      final shutter = find.byKey(const ValueKey('scan-capture'));
      final capture = tester.widget<FilledButton>(shutter).onPressed!;
      capture();
      capture();
      await settle(tester);
      expect(camera.angles, [CaptureAngle.front]);
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(find.byType(_PreviewStub), findsNothing);
      expect(find.textContaining('photo took too long'), findsOneWidget);
      expect(shutter, findsNothing);
      await tester.tap(find.text('Retry'));
      await settle(tester);
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(camera.angles, [
        CaptureAngle.front,
        CaptureAngle.side,
        CaptureAngle.side,
      ]);
      expect(find.text('Review both photos'), findsOneWidget);
      expect(vault.entries, isEmpty);
      expect(camera.secure, [true]);
      await disposeApp(tester);
      expect(camera.secure, [true, false]);
    },
  );

  testWidgets(
    'a stalled preview times out only in the foreground and can restart',
    (tester) async {
      final camera = _Camera()..previews.add(const Stream.empty());
      await _mount(tester, camera, _Vault());
      await tester.tap(find.byKey(const ValueKey('scan-permission')));
      await settle(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 15));
      expect(find.text('Retry'), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 13));
      await tester.pump();
      expect(find.textContaining('preview didn’t start'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await settle(tester);
      final shutter = find.byKey(const ValueKey('scan-capture'));
      expect(tester.widget<FilledButton>(shutter).onPressed, isNotNull);
      expect(camera.secure, [true]);
      await disposeApp(tester);
      expect(camera.secure, [true, false]);
    },
  );

  testWidgets(
    'rejects poor quality, then reviews and saves both accepted photos',
    (tester) async {
      final camera = _Camera(
        replies: [const RejectedCapture(ScanIssue.dark), _front, _side],
      );
      final vault = _Vault();
      await _mount(tester, camera, vault);
      await tester.tap(find.byKey(const ValueKey('scan-permission')));
      await settle(tester);
      final shutter = find.byKey(const ValueKey('scan-capture'));
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(find.text('Face a brighter, even light.'), findsOneWidget);
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(find.text('Side-angle photo'), findsOneWidget);
      await tester.ensureVisible(shutter);
      await tester.tap(shutter);
      await settle(tester);
      expect(find.text('Review both photos'), findsOneWidget);
      expect(camera.angles, [
        CaptureAngle.front,
        CaptureAngle.front,
        CaptureAngle.side,
      ]);
      expect(vault.entries, isEmpty);
      final save = find.byKey(const ValueKey('scan-save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await settle(tester);
      expect(vault.entries.values.single, hasLength(2));
      expect(find.text('Saved'), findsOneWidget);
      expect(camera.secure, [true, false]);
      await disposeApp(tester);
    },
  );

  testWidgets('repeated scans show a check-in instead of the scan action', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    await tester.runAsync(
      () => db.wellbeingDao.ensureOpen(
        kind: WellbeingFlagKind.scanFrequency.storageKey,
        severity: 1,
        at: _now,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          scanPhotoVaultProvider.overrideWithValue(_Vault()),
          clockProvider.overrideWithValue(() => _now),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ScanScreen(),
        ),
      ),
    );
    await settle(tester);

    expect(find.text('Let’s pause for a moment'), findsOneWidget);
    expect(find.text('Start a face scan'), findsNothing);

    await tester.tap(find.text('I’m okay'));
    await settle(tester);
    expect(find.text('Start a face scan'), findsWidgets);
    await tester.runAsync(() async {
      expect(await db.wellbeingDao.open(), isEmpty);
    });
    await disposeApp(tester);
  });

  test(
    'history includes bad geometry and reads legacy and v2 reports by ID',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = ScanRepository(db, _Vault());
      const current = FaceGeometry(
        lengthToWidth: 1.5,
        eyeSpacing: .41,
        sideDifference: .04,
        lowerContourWidth: .8,
        browToNoseShare: .45,
        shape: FaceShape.uncertain,
      );
      await _seedScan(db, 'v1', _now, jsonEncode(_geometry.toJson()));
      await _seedScan(db, 'v2', _now, jsonEncode(current.toJson()));
      await _seedScan(db, 'broken', _now.add(const Duration(days: 1)), '[]');

      final page = await repository.watchHistory(2).first;
      expect(page.items.map((scan) => scan.id), ['broken', 'v2']);
      expect(page.hasOlder, isTrue);
      expect((await repository.watchScan('broken').first)?.geometry, isNull);
      expect(
        (await repository.watchScan('v1').first)?.geometry?.toJson(),
        _geometry.toJson(),
      );
      expect(
        (await repository.watchScan('v2').first)?.geometry?.toJson(),
        current.toJson(),
      );
    },
  );

  testWidgets(
    'timeline builds visible metadata and loads an older batch on request',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() => tester.runAsync(db.close));
      final camera = _Camera();
      final vault = _Vault();
      await tester.runAsync(() async {
        for (var day = 1; day <= 30; day++) {
          await _seedScan(db, 'scan-$day', DateTime.utc(2026, 11, day), '{}');
        }
      });
      await _mountTimeline(tester, db, camera, vault);
      expect(find.byKey(const ValueKey('scan-30')), findsOneWidget);
      expect(find.byKey(const ValueKey('scan-10')), findsNothing);
      final oldest = find.byKey(const ValueKey('scan-1'));
      expect(oldest, findsNothing);
      final load = find.text('Load older scans');
      await tester.scrollUntilVisible(load, 400, maxScrolls: 35);
      await tester.tap(load);
      await settle(tester);
      await tester.scrollUntilVisible(oldest, 320);
      expect(oldest, findsOneWidget);
      expect(find.text('Load older scans'), findsNothing);
      expect(vault.reads, isEmpty);
      await disposeApp(tester);
    },
  );

  testWidgets(
    'an unreadable report can be deleted without opening other scans or photos',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() => tester.runAsync(db.close));
      final camera = _Camera();
      final vault = _Vault();
      final broken = 'a' * 32;
      final good = 'b' * 32;
      await tester.runAsync(() async {
        await _seedScan(db, good, _now, jsonEncode(_geometry.toJson()));
        await _seedScan(
          db,
          broken,
          _now.add(const Duration(days: 1)),
          'invalid document',
        );
        await vault.store(broken, _photo, _photo);
        await vault.store(good, _photo, _photo);
      });
      await _mountTimeline(tester, db, camera, vault);
      await tester.tap(find.byKey(ValueKey(broken)));
      await settle(tester);
      expect(find.byType(SavedScanScreen), findsOneWidget);
      expect(
        find.textContaining('couldn’t access the encrypted scan'),
        findsOneWidget,
      );
      expect(vault.reads, isEmpty);

      await tester.tap(find.byTooltip('Delete scan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(vault.entries.keys, containsAll([good, broken]));

      await tester.tap(find.byTooltip('Delete scan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await settle(tester);
      expect(find.byType(PhotoTimelineScreen), findsOneWidget);
      expect(find.byKey(ValueKey(broken)), findsNothing);
      expect(find.byKey(ValueKey(good)), findsOneWidget);
      expect(vault.entries.keys, [good]);
      expect(vault.reads, isEmpty);
      expect(
        (await tester.runAsync(() => db.select(db.faceScans).get()))!.single.id,
        good,
      );
      await disposeApp(tester);
    },
  );

  testWidgets('a comparison only opens real saved dates and secures photos', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final camera = _Camera();
    final vault = _Vault();
    await tester.runAsync(() async {
      final repository = ScanRepository(db, vault);
      await repository.save(_front, _side, _now);
      await repository.save(_front, _side, _now.add(const Duration(days: 2)));
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          faceCaptureProvider.overrideWithValue(camera),
          scanPhotoVaultProvider.overrideWithValue(vault),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PhotoTimelineScreen(),
        ),
      ),
    );
    await settle(tester);
    expect(vault.reads, isEmpty);
    await tester.tap(find.text('Compare photos'));
    await settle(tester);
    expect(vault.reads, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Compare photos').last);
    await settle(tester);
    expect(find.byType(Slider), findsOneWidget);
    expect(vault.reads.map((read) => read.$2), [
      CaptureAngle.front,
      CaptureAngle.front,
    ]);
    expect(vault.reads.map((read) => read.$1).toSet(), hasLength(2));
    expect(find.text('Earlier scan'), findsWidgets);
    expect(find.text('Later scan'), findsWidgets);
    expect(camera.secure, [true]);
    await disposeApp(tester);
    expect(camera.secure, [true, false]);
  });
}

Future<void> _seedScan(
  AppDatabase db,
  String id,
  DateTime date,
  String geometry,
) => db
    .into(db.faceScans)
    .insert(
      FaceScansCompanion.insert(
        id: id,
        takenAt: date,
        geometry: geometry,
        ready: const Value(true),
      ),
    );

Future<void> _mountTimeline(
  WidgetTester tester,
  AppDatabase db,
  _Camera camera,
  _Vault vault,
) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const PhotoTimelineScreen()),
      GoRoute(
        path: faceScanPath,
        name: faceScanRouteName,
        builder: (_, state) =>
            SavedScanScreen(id: state.pathParameters[faceScanIdParameter]!),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        faceCaptureProvider.overrideWithValue(camera),
        scanPhotoVaultProvider.overrideWithValue(vault),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await settle(tester);
}

Future<void> _mount(WidgetTester tester, _Camera camera, _Vault vault) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(() => tester.runAsync(db.close));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        faceCaptureProvider.overrideWithValue(camera),
        scanPhotoVaultProvider.overrideWithValue(vault),
        cameraPreviewProvider.overrideWithValue(
          (created) => _PreviewStub(created),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final saved = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const ScanCaptureScreen()),
                );
                if (saved != true || !context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Saved')));
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Start'));
  await settle(tester);
}

class _PreviewStub extends StatefulWidget {
  const _PreviewStub(this.created);
  final ValueChanged<int> created;

  @override
  State<_PreviewStub> createState() => _PreviewStubState();
}

class _PreviewStubState extends State<_PreviewStub> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.created(7));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

class _Camera implements FaceCapture {
  _Camera({this.access = CameraAccess.granted, this.replies = const []});
  final CameraAccess access;
  final List<CaptureResult> replies;
  final angles = <CaptureAngle>[];
  final secure = <bool>[];
  final previews = <Stream<PreviewState>>[];

  @override
  Stream<PreviewState> previewStates(int view) => previews.isEmpty
      ? Stream.value(PreviewState.streaming)
      : previews.removeAt(0);

  @override
  Future<CaptureResult> capture(int view, CaptureAngle angle) async {
    angles.add(angle);
    return replies[angles.length - 1];
  }

  @override
  Future<CameraAccess> requestCamera() async => access;

  @override
  Future<void> secureWindow(bool value) async => secure.add(value);
}

class _Vault implements ScanPhotoVault {
  final entries = <String, List<Uint8List>>{};
  final reads = <(String, CaptureAngle)>[];

  @override
  Future<void> store(String id, Uint8List front, Uint8List side) async {
    entries[id] = [front, side];
  }

  @override
  Future<Uint8List?> read(String id, CaptureAngle angle) async {
    reads.add((id, angle));
    return entries[id]?[angle.index];
  }

  @override
  Future<void> erase(String id) async => entries.remove(id);

  @override
  Future<void> reset() async => entries.clear();
}
