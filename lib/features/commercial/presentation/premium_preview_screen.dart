import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_brand.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../application/commercial_providers.dart';
import '../application/commercial_routes.dart';
import '../domain/entitlements.dart';

class PremiumPreviewScreen extends ConsumerWidget {
  const PremiumPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tier =
        ref.watch(entitlementProvider).valueOrNull?.tier ?? AccessTier.free;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.premiumPreview),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: AppBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                AppSurface(
                  gradient: AppGradients.hero,
                  borderColor: AppColors.premium.withValues(alpha: .26),
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppBrandMark(size: 58),
                      const SizedBox(height: 18),
                      Text(l10n.premiumTitle, style: AppTypography.h1),
                      const SizedBox(height: 8),
                      Text(
                        l10n.premiumPreviewNote,
                        style: AppTypography.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _TierCard(
                  title: l10n.premiumFree,
                  subtitle: tier == AccessTier.free
                      ? l10n.premiumCurrent
                      : null,
                  items: [
                    l10n.premiumFreeHabits,
                    l10n.premiumFreePhotos,
                    l10n.premiumFreeControl,
                  ],
                  current: tier == AccessTier.free,
                ),
                const SizedBox(height: 12),
                _TierCard(
                  title: l10n.premiumTier,
                  subtitle: l10n.premiumPlanned,
                  items: [l10n.premiumMoreStyle, l10n.premiumDeepCoach],
                  proposed: true,
                ),
                const SizedBox(height: 16),
                AppSurface(
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  color: AppColors.backgroundRaised,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppIconBadge(
                        icon: Icons.lock_outline_rounded,
                        color: AppColors.success,
                        size: 38,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.premiumNoAccount,
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(commercialReturnPath);
                    }
                  },
                  child: Text(l10n.premiumBack),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.title,
    required this.items,
    this.subtitle,
    this.proposed = false,
    this.current = false,
  });

  final String title;
  final String? subtitle;
  final List<String> items;
  final bool proposed;
  final bool current;

  @override
  Widget build(BuildContext context) {
    const premium = AppColors.premium;
    return AppSurface(
      gradient: proposed
          ? LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [premium.withValues(alpha: .13), AppColors.surface],
            )
          : AppGradients.surface,
      borderColor: proposed
          ? premium.withValues(alpha: .38)
          : current
          ? AppColors.accent.withValues(alpha: .34)
          : AppColors.border,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: proposed
                    ? Icons.auto_awesome_rounded
                    : Icons.check_rounded,
                color: proposed ? premium : AppColors.success,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.h2),
                    if (subtitle case final info?) ...[
                      const SizedBox(height: 2),
                      Text(info, style: AppTypography.bodyMedium),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      proposed
                          ? Icons.auto_awesome_outlined
                          : Icons.check_rounded,
                      size: 18,
                      color: proposed ? premium : AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item, style: AppTypography.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
