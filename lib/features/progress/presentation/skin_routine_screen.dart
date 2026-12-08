import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/date_key.dart';
import '../../today/application/today_providers.dart';
import '../application/progress_providers.dart';
import '../data/routine_store.dart';
import '../domain/skincare_routine.dart';

class SkinRoutineScreen extends ConsumerStatefulWidget {
  const SkinRoutineScreen({super.key});

  @override
  ConsumerState<SkinRoutineScreen> createState() => _SkinRoutineScreenState();
}

class _SkinRoutineScreenState extends ConsumerState<SkinRoutineScreen> {
  bool _busy = false;

  Future<void> _update(Future<void> Function(RoutineStore) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final store = await ref.read(routineStoreProvider.future);
      await action(store);
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.routineError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final observation = ref.watch(skinObservationProvider);
    final notes = ref.watch(recentSkinObservationsProvider).valueOrNull ?? [];
    final today = ref.watch(todayKeyProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routineTitle)),
      body: AppBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(l10n.routineIntro, style: AppTypography.bodyLarge),
            const SizedBox(height: 16),
            for (final time in RoutineTime.values)
              _RoutineCard(
                time: time,
                busy: _busy,
                onSelect: (step, enabled) =>
                    _update((store) => store.select(time, step, enabled)),
                onDone: () => _update((store) => store.complete(time, today)),
              ),
            const SizedBox(height: 16),
            AppSectionHeader(title: l10n.skinObservationTitle),
            const SizedBox(height: 6),
            Text(l10n.skinObservationHint, style: AppTypography.bodyMedium),
            const SizedBox(height: 12),
            observation.when(
              loading: () => AppStatePanel(
                title: l10n.skinObservationTitle,
                loading: true,
              ),
              error: (_, _) => AppStatePanel(
                title: l10n.routineError,
                icon: Icons.lock_outline_rounded,
              ),
              data: (selected) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final option in SkinObservation.values)
                        ChoiceChip(
                          label: Text(_observation(l10n, option)),
                          selected: option == selected,
                          onSelected: _busy
                              ? null
                              : (active) => _update(
                                  (store) => store.recordObservation(
                                    today,
                                    active ? option : null,
                                  ),
                                ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.skinRecentObservations, style: AppTypography.h2),
              for (final entry in notes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_observation(l10n, entry.note)),
                  subtitle: Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(entry.day),
                  ),
                  trailing: IconButton(
                    tooltip: dateKey(entry.day) == today
                        ? l10n.skinObservationDelete
                        : l10n.delete,
                    onPressed: _busy
                        ? null
                        : () => _update(
                            (store) => store.recordObservation(
                              dateKey(entry.day),
                              null,
                            ),
                          ),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoutineCard extends ConsumerWidget {
  const _RoutineCard({
    required this.time,
    required this.busy,
    required this.onSelect,
    required this.onDone,
  });

  final RoutineTime time;
  final bool busy;
  final void Function(RoutineStep, bool) onSelect;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final done = ref.watch(routineCompleteProvider(time));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurface(
        radius: 22,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: ref
            .watch(routineStepsProvider(time))
            .when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.routineError),
              ),
              data: (steps) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: AppIconBadge(
                      icon: time == RoutineTime.morning
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 40,
                    ),
                    title: Text(
                      time == RoutineTime.morning
                          ? l10n.routineMorning
                          : l10n.routineEvening,
                      style: AppTypography.h3,
                    ),
                  ),
                  for (final step in time.available)
                    CheckboxListTile(
                      title: Text(_step(l10n, step)),
                      value: steps.contains(step),
                      onChanged: busy
                          ? null
                          : (enabled) => onSelect(step, enabled ?? false),
                    ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: OutlinedButton(
                      onPressed:
                          busy || steps.isEmpty || done.valueOrNull != false
                          ? null
                          : onDone,
                      child: Text(
                        done.valueOrNull == true
                            ? l10n.routineDoneToday
                            : l10n.routineFinish,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }
}

String _step(AppLocalizations l10n, RoutineStep step) => switch (step) {
  RoutineStep.cleanse => l10n.routineCleanse,
  RoutineStep.moisturize => l10n.routineMoisturize,
  RoutineStep.sunscreen => l10n.routineSun,
};

String _observation(AppLocalizations l10n, SkinObservation value) =>
    switch (value) {
      SkinObservation.similar => l10n.skinAppearanceSame,
      SkinObservation.dry => l10n.skinAppearanceDry,
      SkinObservation.shiny => l10n.skinAppearanceShiny,
      SkinObservation.uneven => l10n.skinAppearanceUneven,
      SkinObservation.unsure => l10n.skinAppearanceUnsure,
    };
