import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/reminders_providers.dart';

/// Wraps the app (used in main.dart only) so reminders are re-applied at start.
class ReminderBoot extends ConsumerWidget {
  final Widget child;

  const ReminderBoot({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(remindersBootProvider);
    return child;
  }
}
