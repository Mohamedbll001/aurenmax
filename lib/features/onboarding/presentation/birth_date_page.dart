import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/onboarding_controller.dart';
import '../domain/age_gate.dart';
import 'onboarding_page_layout.dart';

class BirthDatePage extends ConsumerStatefulWidget {
  const BirthDatePage({
    super.key,
    required this.onAdult,
    required this.onUnderAge,
    this.recheck = false,
  });

  final VoidCallback onAdult;
  final VoidCallback onUnderAge;
  final bool recheck;

  @override
  ConsumerState<BirthDatePage> createState() => _BirthDatePageState();
}

class _BirthDatePageState extends ConsumerState<BirthDatePage> {
  final _year = TextEditingController();
  final _month = TextEditingController();
  final _day = TextEditingController();
  bool _invalid = false;
  bool _busy = false;
  bool _storageError = false;

  int? _number(TextEditingController controller) =>
      int.tryParse(asciiDigits(controller.text));

  bool get _hasDate =>
      _year.text.length == 4 && _month.text.isNotEmpty && _day.text.isNotEmpty;

  Future<void> _submit() async {
    if (_busy || !_hasDate) return;
    final date = parseBirthDate(_number(_year), _number(_month), _number(_day));
    final now = ref.read(clockProvider)();
    if (date == null || !isValidBirthDate(date, now)) {
      setState(() => _invalid = true);
      return;
    }
    if (!isAdult(date, now)) {
      ref.read(onboardingControllerProvider.notifier).setBirthDate(null);
      widget.onUnderAge();
      return;
    }

    final controller = ref.read(onboardingControllerProvider.notifier);
    if (widget.recheck) {
      setState(() {
        _busy = true;
        _storageError = false;
      });
      try {
        await controller.confirmExistingAge(date);
      } catch (_) {
        if (mounted) setState(() => _storageError = true);
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    } else {
      controller.setBirthDate(date);
      widget.onAdult();
    }
  }

  @override
  void dispose() {
    _year.dispose();
    _month.dispose();
    _day.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label, int length) =>
      TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        enabled: !_busy,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]')),
          LengthLimitingTextInputFormatter(length),
        ],
        decoration: InputDecoration(labelText: label),
        onChanged: (_) => setState(() {
          _invalid = false;
          _storageError = false;
        }),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingPageLayout(
      title: l10n.birthDateTitle,
      subtitle: widget.recheck ? l10n.birthDateRecheck : l10n.birthDateBody,
      buttonLabel: l10n.continueLabel,
      onPressed: _hasDate && !_busy ? _submit : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _field(_year, l10n.birthYear, 4),
          const SizedBox(height: 12),
          _field(_month, l10n.birthMonth, 2),
          const SizedBox(height: 12),
          _field(_day, l10n.birthDay, 2),
          if (_storageError) ...[
            const SizedBox(height: 12),
            Semantics(liveRegion: true, child: Text(l10n.onboardingSaveError)),
          ],
          if (_invalid) ...[
            const SizedBox(height: 12),
            Semantics(liveRegion: true, child: Text(l10n.invalidBirthDate)),
          ],
        ],
      ),
    );
  }
}
