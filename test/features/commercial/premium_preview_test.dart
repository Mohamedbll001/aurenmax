import 'package:aurenmax/features/commercial/domain/entitlements.dart';
import 'package:aurenmax/features/commercial/presentation/premium_preview_screen.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the installed app provides free entitlements offline', () async {
    final access = await const OfflineEntitlementService().current();
    expect(access.tier, AccessTier.free);
    expect(PremiumFeature.values.any(access.allows), isFalse);
    const premium = Entitlement(
      tier: AccessTier.premium,
      enabled: {PremiumFeature.reportExport},
    );
    expect(premium.allows(PremiumFeature.reportExport), isTrue);
    expect(premium.allows(PremiumFeature.extendedCoach), isFalse);
  });

  testWidgets(
    'the preview labels the current tier and offers no purchase action',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PremiumPreviewScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your current plan'), findsOneWidget);
      expect(
        find.text(
          'This is a preview. Purchases and subscriptions are unavailable here.',
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(find.text('Back to AurenMax'), 250);
      expect(
        find.widgetWithText(FilledButton, 'Back to AurenMax'),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
