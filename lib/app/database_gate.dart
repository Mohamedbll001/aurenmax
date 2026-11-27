import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database_providers.dart';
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
          loading: () => const _GateScreen(
            child: Image(
              image: AssetImage('assets/logo/logo_white.png'),
              width: 96,
              semanticLabel: 'AurenMax',
            ),
          ),
          error: (error, _) => _GateScreen(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'AurenMax could not open its secure database.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text('$error', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(appDatabaseProvider);
                      ref.invalidate(launchCountProvider);
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        );
  }
}

class _GateScreen extends StatelessWidget {
  final Widget child;

  const _GateScreen({required this.child});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Scaffold(body: Center(child: child)),
    );
  }
}
