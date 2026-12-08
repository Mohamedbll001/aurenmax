import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database_providers.dart';
import '../features/localization/application/locale_resolution.dart';
import '../features/reminders/application/reminders_providers.dart';
import '../features/reminders/domain/reminder_models.dart';
import '../features/scan/application/scan_providers.dart';
import '../l10n/app_localizations.dart';
import 'app_brand.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/app_typography.dart';
import 'ui/app_components.dart';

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
        body: AppBackdrop(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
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
      await scheduler.replace(quiet: QuietHours.defaults, reminders: const []);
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
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: AppSurface(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIconBadge(
              icon: Icons.lock_outline_rounded,
              color: AppColors.warning,
              size: 52,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.databaseError,
              textAlign: TextAlign.center,
              style: AppTypography.h3,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _busy ? null : _retry,
                child: Text(l10n.tryAgain),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _confirmReset,
              child: Text(l10n.resetData),
            ),
            if (_busy) ...[
              const SizedBox(height: 8),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
