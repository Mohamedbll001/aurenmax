import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/onboarding/application/onboarding_done_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class AurenMaxApp extends ConsumerWidget {
  const AurenMaxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(onboardingDoneProvider);

    // Do not build the router until we know if onboarding is finished,
    // otherwise /today would flash before the redirect.
    if (!done.hasValue) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: done.hasError
                ? Text('${done.error}')
                : const Image(
                    image: AssetImage('assets/logo/logo_white.png'),
                    width: 96,
                    semanticLabel: 'AurenMax',
                  ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'AurenMax',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: ref.read(routerProvider),
    );
  }
}
