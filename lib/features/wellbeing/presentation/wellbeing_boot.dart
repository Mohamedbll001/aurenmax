import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/wellbeing_providers.dart';

/// Applies the local wellbeing retention policy at startup and on resume.
class WellbeingBoot extends ConsumerStatefulWidget {
  const WellbeingBoot({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<WellbeingBoot> createState() => _WellbeingBootState();
}

class _WellbeingBootState extends ConsumerState<WellbeingBoot> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(wellbeingRetentionProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(wellbeingRetentionProvider);
    return widget.child;
  }
}
