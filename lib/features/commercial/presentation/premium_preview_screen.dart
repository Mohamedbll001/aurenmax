import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_brand.dart';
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumPreview)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppBrandMark(size: 58),
              ),
              const SizedBox(height: 12),
              Text(l10n.premiumTitle, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(l10n.premiumPreviewNote),
              const SizedBox(height: 20),
              _TierCard(
                title: l10n.premiumFree,
                subtitle: tier == AccessTier.free ? l10n.premiumCurrent : null,
                items: [
                  l10n.premiumFreeHabits,
                  l10n.premiumFreePhotos,
                  l10n.premiumFreeControl,
                ],
              ),
              const SizedBox(height: 12),
              _TierCard(
                title: l10n.premiumTier,
                subtitle: l10n.premiumPlanned,
                proposed: true,
                items: [l10n.premiumMoreStyle, l10n.premiumDeepCoach],
              ),
              const SizedBox(height: 16),
              Text(l10n.premiumNoAccount),
              const SizedBox(height: 16),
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
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.title,
    required this.items,
    this.subtitle,
    this.proposed = false,
  });

  final String title;
  final String? subtitle;
  final List<String> items;
  final bool proposed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: proposed
          ? Color.alphaBlend(
              theme.colorScheme.primary.withValues(alpha: .13),
              theme.colorScheme.surface,
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            if (subtitle case final info?) ...[
              const SizedBox(height: 4),
              Text(info, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      proposed ? Icons.auto_awesome_outlined : Icons.check,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
