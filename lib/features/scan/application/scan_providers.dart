import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/android_face_capture.dart';
import '../data/scan_repository.dart';
import '../domain/scan_capture.dart';

final faceCaptureProvider = Provider<FaceCapture>(
  (ref) => const AndroidFaceCapture(),
);
final scanPhotoVaultProvider = Provider<ScanPhotoVault>(
  (ref) => const AndroidFaceCapture(),
);

final scanRepositoryProvider = FutureProvider<ScanRepository>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final repository = ScanRepository(db, ref.watch(scanPhotoVaultProvider));
  await repository.recover();
  return repository;
});

final scanHistoryProvider = StreamProvider.autoDispose.family<ScanHistory, int>(
  (ref, limit) async* {
    final store = await ref.watch(scanRepositoryProvider.future);
    yield* store.watchHistory(limit);
  },
);

final savedScanProvider = StreamProvider.autoDispose.family<SavedScan?, String>(
  (ref, id) async* {
    final store = await ref.watch(scanRepositoryProvider.future);
    yield* store.watchScan(id);
  },
);
