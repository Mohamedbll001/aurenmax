import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/onboarding_controller.dart';
import '../application/onboarding_done_provider.dart';
import '../domain/onboarding_constants.dart';
import 'birth_date_page.dart';
import 'onboarding_page_layout.dart';
import 'welcome_page.dart';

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

  Widget _page(bool recheck) {
    if (recheck) {
      return BirthDatePage(recheck: true, onAdult: () {}, onUnderAge: _block);
    }
    switch (_step) {
      case 0:
        return WelcomePage(onNext: () => _go(1));
      case 1:
        return BirthDatePage(onAdult: () => _go(2), onUnderAge: _block);
      case 2:
        return _ConsentPage(onNext: () => _go(3));
      default:
        return _ProfilePage(onBackToAge: () => _go(1));
    }
  }

  void _block() => setState(() => _blocked = true);

  @override
  Widget build(BuildContext context) {
    final recheck =
        ref.watch(onboardingDoneProvider).valueOrNull ==
        OnboardingAccess.confirmAge;
    if (_blocked) {
      return _UnderAgeView(onRetry: () => setState(() => _blocked = false));
    }
    final l10n = AppLocalizations.of(context);
    final step = recheck ? 1 : _step + 1;
    final total = recheck ? 1 : _stepCount;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _go(_step - 1);
      },
      child: Scaffold(
        body: AppBackdrop(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.stepOf(
                            localizedNumber(l10n, step),
                            localizedNumber(l10n, total),
                          ),
                          style: AppTypography.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppProgressBar(value: step / total, height: 4),
                  const SizedBox(height: 24),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 240),
                      child: KeyedSubtree(
                        key: ValueKey(_step),
                        child: _page(recheck),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
    return OnboardingPageLayout(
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
  bool _storageError = false;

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
    if (_busy) return;
    setState(() {
      _busy = true;
      _storageError = false;
    });
    final result = await ref
        .read(onboardingControllerProvider.notifier)
        .complete();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _storageError = result == OnboardingResult.storageFailure;
    });
    switch (result) {
      case OnboardingResult.success:
      case OnboardingResult.storageFailure:
        break;
      case OnboardingResult.invalidDate:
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
    return OnboardingPageLayout(
      title: l10n.aboutYou,
      subtitle: l10n.profileOptional,
      buttonLabel: l10n.finish,
      onPressed: _busy ? null : _finish,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_storageError) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.onboardingSaveError,
                style: AppTypography.bodyMedium.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _name,
            enabled: !_busy,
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
                  onSelected: _busy ? null : (_) => c.toggleGoal(g),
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
      body: AppBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: AppStatePanel(
                  title: l10n.adultsOnly,
                  message: l10n.underAgeBody,
                  icon: Icons.shield_outlined,
                  actionLabel: l10n.retryBirthDate,
                  onAction: onRetry,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
