import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/localization/application/language_providers.dart';
import '../features/localization/application/locale_resolution.dart';
import '../features/onboarding/application/onboarding_done_provider.dart';
import '../l10n/app_localizations.dart';
import 'app_brand.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'ui/app_components.dart';

class AurenMaxApp extends ConsumerWidget {
  const AurenMaxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(onboardingDoneProvider);
    final language = ref.watch(languageChoiceProvider);
    final locale = ref.watch(appLocaleProvider);

    // Do not build the router until we know if onboarding is finished,
    // otherwise /today would flash before the redirect.
    if (!done.hasValue || language.isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
        home: Builder(
          builder: (context) => Scaffold(
            body: AppBackdrop(
              child: Center(
                child: done.hasError
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: AppStatePanel(
                          title: AppLocalizations.of(context).startupError,
                          icon: Icons.lock_outline_rounded,
                        ),
                      )
                    : const AppBrandLockup(),
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'AurenMax',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      routerConfig: ref.read(routerProvider),
    );
  }
}
