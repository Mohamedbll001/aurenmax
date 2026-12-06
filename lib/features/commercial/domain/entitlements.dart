enum AccessTier { free, premium }

enum PremiumFeature { extendedStyling, reportExport, extendedCoach }

class Entitlement {
  const Entitlement({required this.tier, this.enabled = const {}});

  final AccessTier tier;
  final Set<PremiumFeature> enabled;

  bool allows(PremiumFeature feature) =>
      tier == AccessTier.premium && enabled.contains(feature);
}

abstract interface class EntitlementService {
  Future<Entitlement> current();
}

class OfflineEntitlementService implements EntitlementService {
  const OfflineEntitlementService();

  @override
  Future<Entitlement> current() async =>
      const Entitlement(tier: AccessTier.free);
}
