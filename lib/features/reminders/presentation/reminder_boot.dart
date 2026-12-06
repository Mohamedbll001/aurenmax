import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/reminders_providers.dart';

/// Reapplies the encrypted settings at startup and after returning to the app.
class ReminderBoot extends ConsumerStatefulWidget {
  final Widget child;

  const ReminderBoot({super.key, required this.child});

  @override
  ConsumerState<ReminderBoot> createState() => _ReminderBootState();
}

class _ReminderBootState extends ConsumerState<ReminderBoot> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(remindersBootProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(remindersBootProvider);
    return widget.child;
  }
}
