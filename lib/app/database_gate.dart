import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database_providers.dart';
import '../features/localization/application/locale_resolution.dart';
import '../features/reminders/application/reminders_providers.dart';
import '../features/reminders/domain/reminder_models.dart';
import '../features/scan/application/scan_providers.dart';
import '../l10n/app_localizations.dart';
import 'app_brand.dart';
import 'theme/app_theme.dart';

/// Shows [child] only after the encrypted database is open.
/// If it cannot be opened, shows an error instead of continuing without it.
class DatabaseGate extends ConsumerWidget {
  final Widget child;

  const DatabaseGate({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(launchCountProvider)
        .when(
          data: (_) => child,
          loading: () => _GateScreen(builder: (_) => const AppBrandLockup()),
          error: (_, _) =>
              _GateScreen(builder: (_) => const _DatabaseRecovery()),
        );
  }
}

class _GateScreen extends StatelessWidget {
  final WidgetBuilder builder;

  const _GateScreen({required this.builder});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      home: Scaffold(
        body: Center(child: Builder(builder: builder)),
      ),
    );
  }
}

class _DatabaseRecovery extends ConsumerStatefulWidget {
  const _DatabaseRecovery();

  @override
  ConsumerState<_DatabaseRecovery> createState() => _DatabaseRecoveryState();
}

class _DatabaseRecoveryState extends ConsumerState<_DatabaseRecovery> {
  bool _busy = false;

  void _retry() {
    ref.invalidate(appDatabaseProvider);
    ref.invalidate(launchCountProvider);
  }

  Future<void> _confirmReset() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.resetTitle),
        content: Text(l10n.resetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resetData),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      final scheduler = ref.read(notificationSchedulerProvider);
      for (final kind in ReminderKind.values) {
        await scheduler.cancel(kind.id);
      }
      if (!mounted) return;
      await ref.read(scanPhotoVaultProvider).reset();
      if (!mounted) return;
      await ref.read(encryptedDatabaseStoreProvider).reset();
      if (mounted) _retry();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).resetFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.databaseError, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _busy ? null : _retry,
            child: Text(l10n.tryAgain),
          ),
          TextButton(
            onPressed: _busy ? null : _confirmReset,
            child: Text(l10n.resetData),
          ),
          if (_busy) const CircularProgressIndicator(),
        ],
      ),
    );
  }
}
