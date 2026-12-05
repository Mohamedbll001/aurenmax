import 'dart:async';
import 'dart:convert';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/ai/application/ai_providers.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach_memory/domain/memory_rules.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_controller.dart';
import 'package:aurenmax/features/today/application/today_providers.dart';
import 'package:aurenmax/features/today/data/ai_plan_generator.dart';
import 'package:aurenmax/features/today/domain/plan_generator.dart';
import 'package:aurenmax/features/today/domain/plan_schema.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _goals = ['fitness', 'sleep'];
const _tasks = ['water', 'fitness_strength', 'sleep_fixed_time'];
final _date = DateTime(2026, 11, 28);
final _validPlan = jsonEncode({'taskKeys': _tasks});
final _fallback = buildPlan(
  goals: _goals,
  date: _date,
).map((plan) => plan.key).toList();

class _PlanModel implements AiProvider {
  _PlanModel(this._reply);

  final Stream<String> Function(int) _reply;
  final calls = <List<AiMessage>>[];
  Map<String, Object>? schema;

  @override
  String get name => 'Test planner';

  @override
  Stream<String> chat(
    List<AiMessage> messages, {
    Map<String, Object>? jsonSchema,
  }) {
    calls.add(messages);
    schema = jsonSchema;
    return _reply(calls.length);
  }
}

Future<List<String>> _generate(
  PlanGenerator generator, {
  PlanCancellation? cancellation,
  String? memory,
}) => generator.generate(
  goals: _goals,
  date: _date,
  cancellation: cancellation ?? PlanCancellation(),
  memoryContext: memory,
);

void main() {
  test('valid structured selection uses goals and approved memory without free text', () async {
    final model = _PlanModel((_) => Stream.value(_validPlan));
    final memory =
        'User-approved memory data (JSON): [{"category":"goal","text":"a short home workout"}]';
    expect(await _generate(AiPlanGenerator(model), memory: memory), _tasks);
    expect(model.schema, planSchema(allowedPlanKeys(_goals)));
    expect(model.calls.single[1].content, memory);
    expect(model.calls.single[1].role, AiRole.user);
    final request =
        jsonDecode(model.calls.single.last.content) as Map<String, dynamic>;
    expect(request.keys, unorderedEquals(['date', 'goals', 'responseSchema']));
    expect(request['goals'], _goals);
  });

  test('decoder rejects malformed, unsafe, duplicate and unsupported recommendations', () {
    final allowed = allowedPlanKeys(_goals);
    for (final invalid in [
      'not JSON',
      '{"taskKeys":["water","fitness_strength","sleep_fixed_time"],"instructions":"diet advice"}',
      '{"tasks":["water","fitness_strength","sleep_fixed_time"]}',
      '{"taskKeys":["water","water","sleep_fixed_time"]}',
      '{"taskKeys":["water","fitness_strength",42]}',
      '{"taskKeys":["water","fitness_strength"]}',
      '{"taskKeys":["water","fitness_strength","fitness_walk","fitness_posture","sleep_fixed_time","sleep_screens_off"]}',
      '{"taskKeys":["fitness_walk","fitness_strength","sleep_fixed_time"]}',
      '{"taskKeys":["water","fitness_strength","skin_morning"]}',
      '{"taskKeys":["water","fitness_strength","extreme_diet"]}',
    ]) {
      expect(decodePlan(invalid, allowed), isNull, reason: invalid);
    }
    expect(
      decodePlan(
        '{"taskKeys":["fitness_strength","water","sleep_fixed_time"]}',
        allowed,
      ),
      _tasks,
    );
  });

  test(
    'retries malformed output once and uses a deterministic fallback',
    () async {
      final recovers = _PlanModel(
        (attempt) => Stream.value(attempt == 1 ? 'oops' : _validPlan),
      );
      expect(await _generate(AiPlanGenerator(recovers)), _tasks);
      expect(recovers.calls, hasLength(2));

      final repeats = _PlanModel((_) => Stream.value('oops'));
      expect(await _generate(AiPlanGenerator(repeats)), _fallback);
      expect(repeats.calls, hasLength(2));

      final unavailable = _PlanModel(
        (_) =>
            Stream.error(const AiException(AiFailure.unavailable, 'offline')),
      );
      expect(await _generate(AiPlanGenerator(unavailable)), _fallback);
      expect(unavailable.calls, hasLength(1));
      expect(
        await _generate(
          AiPlanGenerator(const UnavailableAiProvider('offline')),
        ),
        _fallback,
      );
    },
  );

  test('times out and cancels a silent response', () async {
    final stopped = Completer<void>();
    final silent = StreamController<String>(onCancel: stopped.complete);
    final model = _PlanModel((_) => silent.stream);
    expect(
      await _generate(
        AiPlanGenerator(model, timeout: const Duration(milliseconds: 30)),
      ),
      _fallback,
    );
    await stopped.future.timeout(const Duration(seconds: 1));
    expect(model.calls, hasLength(1));
    await silent.close();
  });

  test('cancellation stops model work and prevents retries', () async {
    final started = Completer<void>();
    final stopped = Completer<void>();
    final silent = StreamController<String>(
      onListen: started.complete,
      onCancel: stopped.complete,
    );
    final model = _PlanModel((_) => silent.stream);
    final cancellation = PlanCancellation();
    final pending = _generate(
      AiPlanGenerator(model),
      cancellation: cancellation,
    );
    await started.future;
    cancellation.cancel();
    expect(await pending.timeout(const Duration(seconds: 1)), _fallback);
    await stopped.future.timeout(const Duration(seconds: 1));
    expect(model.calls, hasLength(1));
    await silent.close();
  });

  test('Today persists AI keys once and retains completion and rewards after refresh', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.profileDao.saveProfile(
      UserProfilesCompanion(goalsJson: Value(jsonEncode(_goals))),
    );
    await db.coachMemoriesDao.save(
      category: MemoryCategory.goal,
      text: 'Prefer evening workouts',
      enabled: true,
    );
    await db.coachMemoriesDao.save(
      category: MemoryCategory.goal,
      text: 'This stays local',
      enabled: false,
    );
    final model = _PlanModel((_) => Stream.value(_validPlan));
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        aiProvider.overrideWithValue(model),
        clockProvider.overrideWithValue(() => _date),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(todayTasksProvider, (_, _) {});
    addTearDown(subscription.close);

    final tasks = await container.read(todayTasksProvider.future);
    expect(tasks.map((task) => task.taskKey), _tasks);
    final sent = model.calls.single.map((m) => m.content).join();
    expect(sent, contains('Prefer evening workouts'));
    expect(sent, isNot(contains('This stays local')));

    final service = GamificationService(db);
    final reward = await service.completeTask(
      tasks.first.date,
      tasks.first.taskKey,
    );
    expect(reward.xpGained, 10);
    expect(reward.streak.current, 1);
    expect(reward.unlocked, contains('first_step'));

    container.invalidate(todayTasksProvider);
    final restored = await container.read(todayTasksProvider.future);
    expect(
      restored.map((task) => (task.id, task.taskKey)),
      tasks.map((task) => (task.id, task.taskKey)),
    );
    expect(restored.first.done, isTrue);
    expect(model.calls, hasLength(1));
    expect(
      (await service.completeTask(
        tasks.first.date,
        tasks.first.taskKey,
      )).xpGained,
      0,
    );
  });
}
