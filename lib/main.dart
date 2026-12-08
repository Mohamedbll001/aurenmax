import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/database_gate.dart';
import 'features/reminders/presentation/reminder_boot.dart';
import 'features/wellbeing/presentation/wellbeing_boot.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: DatabaseGate(
        child: ReminderBoot(child: WellbeingBoot(child: AurenMaxApp())),
      ),
    ),
  );
}
