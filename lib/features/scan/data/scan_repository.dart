import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../wellbeing/domain/wellbeing_rules.dart';
import '../domain/face_geometry.dart';
import '../domain/scan_capture.dart';

enum ScanSaveResult { saved, cooldown, invalid }

class ScanSummary {
  const ScanSummary(this.id, this.takenAt);

  final String id;
  final DateTime takenAt;
}

class SavedScan extends ScanSummary {
  const SavedScan(super.id, super.takenAt, this.geometry);

  final FaceGeometry? geometry;
}

typedef ScanHistory = ({List<ScanSummary> items, bool hasOlder});

class ScanRepository {
  ScanRepository(this.db, this.vault);

  final AppDatabase db;
  final ScanPhotoVault vault;
  Future<void>? _recovery;
  Future<void> _writes = Future<void>.value();
  static const _cooldownKey = 'last_saved_face_scan';
  static const _cooldown = Duration(hours: 24);

  /// History projects only IDs and dates. One extra row tells the caller
  /// whether to offer older results, even when there are no readable reports.
  Stream<ScanHistory> watchHistory(int limit) {
    final scans = db.faceScans;
    final query = db.selectOnly(scans)
      ..addColumns([scans.id, scans.takenAt])
      ..where(scans.ready)
      ..orderBy([OrderingTerm.desc(scans.takenAt), OrderingTerm.desc(scans.id)])
      ..limit(limit + 1);
    return query.watch().map(
      (rows) => (
        items: [
          for (final row in rows.take(limit))
            ScanSummary(row.read(scans.id)!, row.read(scans.takenAt)!),
        ],
        hasOlder: rows.length > limit,
      ),
    );
  }

  Stream<SavedScan?> watchScan(String id) {
    final query = db.select(db.faceScans)
      ..where((scan) => scan.id.equals(id) & scan.ready);
    return query.watchSingleOrNull().map(
      (scan) => scan == null
          ? null
          : SavedScan(scan.id, scan.takenAt, _readGeometry(scan.geometry)),
    );
  }

  Future<bool> canSave(DateTime now) => _serial(() async {
    await recover();
    final eligible = await _eligible(now);
    if (!eligible) await _recordBlockedAttempt(now);
    return eligible;
  });

  Future<void> recover() {
    return _recovery ??= _recoverPending().onError((
      Object error,
      StackTrace stack,
    ) {
      _recovery = null;
      Error.throwWithStackTrace(error, stack);
    });
  }

  Future<bool> _eligible(DateTime now) async {
    final stored = await db.settingsDao.getValue(_cooldownKey);
    final savedAt = DateTime.tryParse(stored ?? '');
    return savedAt == null || now.difference(savedAt) >= _cooldown;
  }

  Future<ScanSaveResult> save(
    AcceptedCapture front,
    AcceptedCapture side,
    DateTime now,
  ) => _serial(() => _save(front, side, now));

  Future<ScanSaveResult> _save(
    AcceptedCapture front,
    AcceptedCapture side,
    DateTime now,
  ) async {
    final geometry = front.geometry;
    if (geometry == null || side.geometry != null) {
      return ScanSaveResult.invalid;
    }
    await recover();
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final reserved = await db.transaction(() async {
      if (!await _eligible(now)) return false;
      final live = await (db.select(
        db.faceScans,
      )..where((scan) => scan.ready.not())).get();
      if (live.isNotEmpty) return false;
      await db
          .into(db.faceScans)
          .insert(
            FaceScansCompanion.insert(
              id: id,
              takenAt: now.toUtc(),
              geometry: jsonEncode(geometry.toJson()),
            ),
          );
      return true;
    });
    if (!reserved) {
      if (!await _eligible(now)) await _recordBlockedAttempt(now);
      return ScanSaveResult.cooldown;
    }
    try {
      await vault.store(id, front.photo, side.photo);
      await db.transaction(() async {
        await (db.update(db.faceScans)..where((scan) => scan.id.equals(id)))
            .write(const FaceScansCompanion(ready: Value(true)));
        await db.settingsDao.setValue(
          _cooldownKey,
          now.toUtc().toIso8601String(),
        );
      });
      return ScanSaveResult.saved;
    } catch (_) {
      await _erase(id);
      rethrow;
    }
  }

  Future<void> delete(String id) => _serial(() async {
    await recover();
    final changed =
        await (db.update(db.faceScans)
              ..where((scan) => scan.id.equals(id) & scan.ready))
            .write(const FaceScansCompanion(ready: Value(false)));
    if (changed != 0) await _erase(id);
  });

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _writes.then((_) => action());
    _writes = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  /// Records an attempt blocked by the cooldown. Three distinct attempts in a
  /// day create one local check-in flag; failures never block the scan flow.
  Future<void> _recordBlockedAttempt(DateTime now) async {
    try {
      await db.transaction(() async {
        final stored = await db.settingsDao.getValue(scanAttemptsSettingKey);
        final decision = recordScanAttempt(decodeScanAttempts(stored), now);
        final encoded = encodeScanAttempts(decision.attempts);
        if (encoded != stored) {
          await db.settingsDao.setValue(scanAttemptsSettingKey, encoded);
        }
        if (!decision.exceeded) return;
        await db.wellbeingDao.ensureOpen(
          kind: WellbeingFlagKind.scanFrequency.storageKey,
          severity: 1,
          at: now,
        );
      });
    } catch (_) {
      // A failed check-in must never block the scan screen itself.
    }
  }

  Future<void> _recoverPending() async {
    final rows = await (db.select(
      db.faceScans,
    )..where((scan) => scan.ready.not())).get();
    for (final row in rows) {
      await _erase(row.id);
    }
  }

  Future<void> _erase(String id) async {
    try {
      await vault.erase(id);
      await (db.delete(db.faceScans)..where((scan) => scan.id.equals(id))).go();
    } catch (_) {
      _recovery = null;
      rethrow;
    }
  }

  FaceGeometry? _readGeometry(String json) {
    try {
      return FaceGeometry.fromJson(jsonDecode(json));
    } on FormatException {
      return null;
    }
  }
}
