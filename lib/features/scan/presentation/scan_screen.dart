import 'package:aurenmax/l10n/app_localizations.dart';

import 'package:flutter/material.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scan)),
      body: Center(child: Text(l10n.scanPlaceholder)),
    );
  }
}
