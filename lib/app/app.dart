import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/localization/application/language_providers.dart';
import '../features/localization/application/locale_resolution.dart';
import '../features/onboarding/application/onboarding_done_provider.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/app_theme.dart';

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
            body: Center(
              child: done.hasError
                  ? Text(AppLocalizations.of(context).startupError)
                  : const Image(
                      image: AssetImage('assets/logo/logo_white.png'),
                      width: 96,
                      semanticLabel: 'AurenMax',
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
