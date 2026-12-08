import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../core/database/database_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../application/language_providers.dart';
import '../domain/language_choice.dart';

class LanguageCard extends ConsumerWidget {
  const LanguageCard({super.key});

  Future<void> _choose(WidgetRef ref, String? code) async {
    final db = await ref.read(appDatabaseProvider.future);
    await saveLanguageChoice(db, code);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(languageChoiceProvider).valueOrNull;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurface(
        radius: 22,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppIconBadge(icon: Icons.language_rounded, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.languageTitle, style: AppTypography.h2),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.languageNote, style: AppTypography.bodyMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const ValueKey('lang-system'),
                  label: Text(l10n.languageSystem),
                  selected: current == null,
                  onSelected: (_) => _choose(ref, null),
                ),
                for (final code in supportedLanguageCodes)
                  ChoiceChip(
                    key: ValueKey('lang-$code'),
                    label: Text(languageNames[code]!),
                    selected: current == code,
                    onSelected: (_) => _choose(ref, code),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
