import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/date_key.dart';
import '../features/localization/application/language_providers.dart';
import '../features/localization/application/locale_resolution.dart';
import '../features/onboarding/application/onboarding_done_provider.dart';
import '../features/today/application/today_providers.dart';
import '../l10n/app_localizations.dart';
import 'app_brand.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'ui/app_components.dart';

class AurenMaxApp extends ConsumerStatefulWidget {
  const AurenMaxApp({super.key});

  @override
  ConsumerState<AurenMaxApp> createState() => _AurenMaxAppState();
}

class _AurenMaxAppState extends ConsumerState<AurenMaxApp> {
  late final AppLifecycleListener _lifecycle;
  Timer? _dayCheck;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _refreshDay,
      onPause: () => _dayCheck?.cancel(),
    );
    _refreshDay();
  }

  void _refreshDay() {
    _dayCheck?.cancel();
    final now = ref.read(clockProvider)();
    if (ref.read(todayKeyProvider) != dateKey(now)) {
      ref.invalidate(todayKeyProvider);
    }
    final midnight = now.isUtc
        ? DateTime.utc(now.year, now.month, now.day + 1)
        : DateTime(now.year, now.month, now.day + 1);
    final remaining = midnight.difference(now);
    // The deadline covers normal midnight. A bounded foreground check covers
    // clock and timezone changes while Android keeps the app active.
    const recheck = Duration(minutes: 1);
    _dayCheck = Timer(remaining < recheck ? remaining : recheck, _refreshDay);
  }

  @override
  void dispose() {
    _dayCheck?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
