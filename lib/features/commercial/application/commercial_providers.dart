import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entitlements.dart';

final entitlementServiceProvider = Provider<EntitlementService>(
  (ref) => const OfflineEntitlementService(),
);

final entitlementProvider = FutureProvider<Entitlement>(
  (ref) => ref.watch(entitlementServiceProvider).current(),
);
