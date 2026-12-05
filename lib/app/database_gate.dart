import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database_providers.dart';
import '../features/localization/application/locale_resolution.dart';
import '../l10n/app_localizations.dart';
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
          loading: () => _GateScreen(
            builder: (_) => const Image(
              image: AssetImage('assets/logo/logo_white.png'),
              width: 96,
              semanticLabel: 'AurenMax',
            ),
          ),
          error: (_, _) => _GateScreen(
            builder: (context) => Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).databaseError,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(appDatabaseProvider);
                      ref.invalidate(launchCountProvider);
                    },
                    child: Text(AppLocalizations.of(context).tryAgain),
                  ),
                ],
              ),
            ),
          ),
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
