import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/onboarding_controller.dart';
import '../domain/age_gate.dart';
import '../domain/onboarding_constants.dart';

const int _stepCount = 4;

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _blocked = false;

  void _go(int step) => setState(() => _step = step);

  Widget _page() {
    switch (_step) {
      case 0:
        return _WelcomePage(onNext: () => _go(1));
      case 1:
        return _AgePage(
          onAdult: () => _go(2),
          onUnderAge: () => setState(() => _blocked = true),
        );
      case 2:
        return _ConsentPage(onNext: () => _go(3));
      default:
        return _ProfilePage(onBackToAge: () => _go(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_blocked) {
      return _UnderAgeView(onRetry: () => setState(() => _blocked = false));
    }
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _go(_step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_step + 1) / _stepCount,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                  backgroundColor: AppColors.surfaceVariant,
                  color: AppColors.accent,
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(key: ValueKey(_step), child: _page()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared layout: scrollable content + one big button at the bottom.
class _PageLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? child;
  final String buttonLabel;
  final VoidCallback? onPressed;

  const _PageLayout({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.h1),
                const SizedBox(height: 8),
                Text(subtitle, style: AppTypography.bodyMedium),
                if (child != null) ...[const SizedBox(height: 24), child!],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: onPressed, child: Text(buttonLabel)),
        ),
      ],
    );
  }
}

class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;

  const _WelcomePage({required this.onNext});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _PageLayout(
      title: l10n.welcome,
      subtitle: l10n.welcomeBody,
      buttonLabel: l10n.getStarted,
      onPressed: onNext,
      child: const Center(
        child: Image(
          image: AssetImage('assets/logo/logo_white.png'),
          width: 96,
          semanticLabel: 'AurenMax',
        ),
      ),
    );
  }
}

class _AgePage extends ConsumerStatefulWidget {
  final VoidCallback onAdult;
  final VoidCallback onUnderAge;

  const _AgePage({required this.onAdult, required this.onUnderAge});

  @override
  ConsumerState<_AgePage> createState() => _AgePageState();
}

class _AgePageState extends ConsumerState<_AgePage> {
  late final TextEditingController _text;
  bool _invalidYear = false;

  @override
  void initState() {
    super.initState();
    final year = ref.read(onboardingControllerProvider).birthYear;
    _text = TextEditingController(text: year?.toString() ?? '');
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final year = int.tryParse(asciiDigits(_text.text));
    final now = ref.read(clockProvider)();
    if (year == null || !isValidBirthYear(year, now)) {
      setState(() => _invalidYear = true);
      return;
    }
    final controller = ref.read(onboardingControllerProvider.notifier);
    if (isAdult(year, now)) {
      controller.setBirthYear(year);
      widget.onAdult();
    } else {
      controller.setBirthYear(null);
      widget.onUnderAge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _PageLayout(
      title: l10n.birthYearTitle,
      subtitle: l10n.birthYearBody,
      buttonLabel: l10n.continueLabel,
      onPressed: _text.text.length == 4 ? _submit : null,
      child: TextField(
        controller: _text,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]')),
          LengthLimitingTextInputFormatter(4),
        ],
        decoration: InputDecoration(
          labelText: l10n.birthYear,
          hintText: localizedNumber(l10n, 1995),
          errorText: _invalidYear
              ? l10n.invalidYear(localizedNumber(l10n, 1995))
              : null,
        ),
        onChanged: (_) => setState(() => _invalidYear = false),
        onSubmitted: (_) {
          if (_text.text.length == 4) _submit();
        },
      ),
    );
  }
}

class _ConsentPage extends ConsumerWidget {
  final VoidCallback onNext;

  const _ConsentPage({required this.onNext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);

    Widget tile(String text, bool value, void Function(bool) onChanged) {
      return CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        title: Text(text, style: AppTypography.bodyLarge),
      );
    }

    final l10n = AppLocalizations.of(context);
    return _PageLayout(
      title: l10n.consentTitle,
      subtitle: l10n.consentInstructions,
      buttonLabel: l10n.continueLabel,
      onPressed: s.allConsentsGranted ? onNext : null,
      child: Column(
        children: [
          tile(l10n.consentPrivacy, s.privacyLocal, c.setPrivacyLocal),
          tile(l10n.consentMedical, s.notMedicalAdvice, c.setNotMedicalAdvice),
          tile(l10n.consentEstimates, s.aiEstimates, c.setAiEstimates),
        ],
      ),
    );
  }
}

class _ProfilePage extends ConsumerStatefulWidget {
  final VoidCallback onBackToAge;

  const _ProfilePage({required this.onBackToAge});

  @override
  ConsumerState<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<_ProfilePage> {
  late final TextEditingController _name;
  bool _busy = false;

  Map<String, String> _goalLabels(AppLocalizations l10n) => {
    'skin': l10n.skin,
    'hair': l10n.hair,
    'grooming': l10n.grooming,
    'fitness': l10n.fitness,
    'sleep': l10n.sleep,
    'confidence': l10n.confidence,
  };

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: ref.read(onboardingControllerProvider).displayName,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    final result = await ref
        .read(onboardingControllerProvider.notifier)
        .complete();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case OnboardingResult.success:
        break; // the router redirects to /today
      case OnboardingResult.invalidYear:
      case OnboardingResult.underAge:
        widget.onBackToAge();
      case OnboardingResult.missingConsent:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).consentMissing)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(onboardingControllerProvider).goals;
    final c = ref.read(onboardingControllerProvider.notifier);

    final l10n = AppLocalizations.of(context);
    final labels = _goalLabels(l10n);
    return _PageLayout(
      title: l10n.aboutYou,
      subtitle: l10n.profileOptional,
      buttonLabel: l10n.finish,
      onPressed: _busy ? null : _finish,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            maxLength: maxDisplayNameLength,
            decoration: InputDecoration(labelText: l10n.nickname),
            onChanged: c.setDisplayName,
          ),
          const SizedBox(height: 16),
          Text(l10n.chooseGoals, style: AppTypography.h2),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in OnboardingGoals.all)
                FilterChip(
                  label: Text(labels[g]!),
                  selected: goals.contains(g),
                  onSelected: (_) => c.toggleGoal(g),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnderAgeView extends StatelessWidget {
  final VoidCallback onRetry;

  const _UnderAgeView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.adultsOnly,
                  style: AppTypography.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.underAgeBody,
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: onRetry,
                  child: Text(l10n.retryBirthYear),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
