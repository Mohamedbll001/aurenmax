import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';

String localizedNumber(AppLocalizations l10n, int number) =>
    NumberFormat('0', l10n.localeName).format(number);

/// Accepts Arabic-Indic and Eastern Arabic-Indic keyboard digits.
String asciiDigits(String text) =>
    text.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (digit) {
      final code = digit[0]!.codeUnitAt(0);
      return (code - (code < 0x06f0 ? 0x0660 : 0x06f0)).toString();
    });
