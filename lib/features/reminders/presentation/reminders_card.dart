import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/reminders_providers.dart';
import '../domain/reminder_models.dart';

String _label(AppLocalizations l10n, ReminderKind k) => switch (k) {
  ReminderKind.plan => l10n.dailyPlan,
  ReminderKind.water => l10n.reminderWater,
  ReminderKind.sleep => l10n.reminderSleep,
};

/// Follows the phone's 12/24 hour setting, like the time picker.
String _clock(BuildContext context, ClockTime t) =>
    TimeOfDay(hour: t.hour, minute: t.minute).format(context);

String _describe(AppLocalizations l10n, ReminderProblem p) => switch (p) {
  TooManyReminders() => l10n.reminderLimit(
    localizedNumber(l10n, maxRemindersPerDay),
  ),
  InsideQuietHours(:final kind) => l10n.reminderTooClose(_label(l10n, kind)),
};

class RemindersCard extends ConsumerStatefulWidget {
  const RemindersCard({super.key});

  @override
  ConsumerState<RemindersCard> createState() => _RemindersCardState();
}

class _RemindersCardState extends ConsumerState<RemindersCard> {
  ReminderConfig? _config;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = await ref.read(remindersServiceProvider.future);
    final config = await service.load();
    if (mounted) setState(() => _config = config);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _askFirst() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.notificationPermission),
        content: Text(
          l10n.notificationPrimer(localizedNumber(l10n, maxRemindersPerDay)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.allow),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _change(ReminderConfig next, {bool enabling = false}) async {
    if (_applying) return;
    final problems = validateReminderChanges(_config ?? next, next);
    if (problems.isNotEmpty) {
      _toast(_describe(AppLocalizations.of(context), problems.first));
      return;
    }
    setState(() => _applying = true);
    try {
      final service = await ref.read(remindersServiceProvider.future);
      if (!mounted) return;
      final scheduler = ref.read(notificationSchedulerProvider);
      if (enabling && !await scheduler.notificationsAllowed()) {
        if (!mounted) return;
        final confirmed = await _askFirst();
        if (!mounted || !confirmed) return;
        if (!await scheduler.requestPermission()) {
          if (mounted) {
            _toast(AppLocalizations.of(context).notificationsOff);
          }
          return;
        }
      }

      if (!mounted) return;
      final saved = await service.save(next);
      if (!mounted) return;
      if (saved.isEmpty) {
        setState(() => _config = next);
      } else {
        _toast(_describe(AppLocalizations.of(context), saved.first));
      }
    } catch (_) {
      if (!mounted) return;
      _toast(AppLocalizations.of(context).reminderScheduleError);
      try {
        await _load();
      } catch (_) {
        // Keep the last displayed settings if storage is unavailable.
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  Future<ClockTime?> _pick(ClockTime initial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    return t == null ? null : ClockTime(t.hour, t.minute);
  }

  Widget _row(AppLocalizations l10n, ReminderConfig config, ReminderKind kind) {
    final s = config.settings[kind]!;
    return Row(
      children: [
        Semantics(
          label: _label(l10n, kind),
          child: Switch(
            key: ValueKey('switch-${kind.key}'),
            value: s.enabled,
            onChanged: _applying
                ? null
                : (v) => _change(
                    config.withSetting(s.copyWith(enabled: v)),
                    enabling: v,
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(_label(l10n, kind), style: AppTypography.bodyLarge),
        ),
        TextButton(
          key: ValueKey('time-${kind.key}'),
          onPressed: _applying
              ? null
              : () async {
                  final t = await _pick(s.time);
                  if (mounted && t != null) {
                    _change(config.withSetting(s.copyWith(time: t)));
                  }
                },
          child: Text(_clock(context, s.time)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = _config;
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
                const AppIconBadge(
                  icon: Icons.notifications_outlined,
                  size: 42,
                ),
                const SizedBox(width: 12),
                Flexible(child: Text(l10n.reminders, style: AppTypography.h2)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.reminderSummary(localizedNumber(l10n, maxRemindersPerDay)),
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 8),
            if (config == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              if (validateReminders(config).isNotEmpty)
                Text(l10n.remindersPaused, style: AppTypography.bodyMedium),
              for (final kind in ReminderKind.values) _row(l10n, config, kind),
              const Divider(height: 24),
              Text(l10n.quietHours, style: AppTypography.bodyLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('quiet-start'),
                      onPressed: _applying
                          ? null
                          : () async {
                              final t = await _pick(config.quiet.start);
                              if (mounted && t != null) {
                                _change(
                                  config.withQuiet(
                                    QuietHours(t, config.quiet.end),
                                  ),
                                );
                              }
                            },
                      child: Text(
                        l10n.quietFrom(_clock(context, config.quiet.start)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('quiet-end'),
                      onPressed: _applying
                          ? null
                          : () async {
                              final t = await _pick(config.quiet.end);
                              if (mounted && t != null) {
                                _change(
                                  config.withQuiet(
                                    QuietHours(config.quiet.start, t),
                                  ),
                                );
                              }
                            },
                      child: Text(
                        l10n.quietTo(_clock(context, config.quiet.end)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
