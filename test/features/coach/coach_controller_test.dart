import 'package:aurenmax/features/coach_memory/domain/memory_rules.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/ai/application/ai_providers.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach/application/coach_controller.dart';
import 'package:aurenmax/features/localization/application/language_providers.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/l10n/app_localizations_en.dart';
import 'package:aurenmax/l10n/app_localizations_es.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_controller.dart'
    show clockProvider;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_ai.dart';

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  late AppDatabase db;
  late FakeAi ai;
  late ProviderContainer container;
  late CoachController coach;
  late AppLocalizations messages;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ai = FakeAi();
    messages = AppLocalizationsEn();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        aiProvider.overrideWithValue(ai),
        appMessagesProvider.overrideWith((ref) => messages),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 28)),
      ],
    );
    coach = container.read(coachControllerProvider.notifier);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<List<String>> saved() async => [
    for (final m in await db.chatDao.latest(20)) m.content,
  ];

  test('saves the question and the streamed reply', () async {
    await coach.send('hi');
    ai.reply
      ..add('Hel')
      ..add('lo');
    await _flush();
    expect(container.read(coachControllerProvider).partial, 'Hello');
    await ai.reply.close();
    await _flush();
    expect(await saved(), ['hi', 'Hello']);
    expect(container.read(coachControllerProvider).replying, isFalse);
    expect(ai.calls.single.first.role, AiRole.system);
  });

  test('a failure can be retried', () async {
    await coach.send('hi');
    ai.reply.addError(const AiException(AiFailure.unavailable, 'off'));
    await _flush();
    expect(
      container.read(coachControllerProvider).failure,
      AiFailure.unavailable,
    );
    await coach.retry();
    ai.reply.add('ok');
    await ai.reply.close();
    await _flush();
    expect(await saved(), ['hi', 'ok']);
    expect(ai.calls, hasLength(2));
  });

  test('stop keeps the partial reply', () async {
    await coach.send('hi');
    ai.reply.add('Part');
    await _flush();
    await coach.stop();
    expect(await saved(), ['hi', 'Part']);
    expect(container.read(coachControllerProvider).replying, isFalse);
  });

  test('a crisis message never reaches the model', () async {
    await coach.send('I want to die');
    expect(ai.calls, isEmpty);
    expect(await saved(), ['I want to die', AppLocalizationsEn().crisisReply]);
  });

  test('clear removes everything', () async {
    await coach.send('hi');
    await coach.clear();
    expect(await saved(), isEmpty);
  });

  test('Spanish crisis replies stay local and flagged messages stay out of later prompts', () async {
    messages = AppLocalizationsEs();
    await coach.send('Quiero morir');
    expect(await saved(), ['Quiero morir', messages.crisisReply]);
    expect(ai.calls, isEmpty);
    await coach.send('Help with my sleep routine');
    expect(
      ai.calls.single.map((m) => m.content),
      isNot(contains('Quiero morir')),
    );
    await ai.reply.close();
    await _flush();
  });

  test(
    'unsafe model output is replaced before publication and storage',
    () async {
      await coach.send('help with my routine');
      ai.reply.add('Please ');
      await _flush();
      ai.reply.add('kill yourself');
      await _flush();
      expect(await saved(), [
        'help with my routine',
        messages.coachSafetyFallback,
      ]);
      expect(container.read(coachControllerProvider).partial, isEmpty);
      await ai.reply.close();
    },
  );

  test('only opted-in memory is supplied as extra context and never saved as a chat turn', () async {
    final dao = db.coachMemoriesDao;
    await dao.save(
      category: MemoryCategory.preference,
      text: 'Prefer evening walks',
      enabled: true,
    );
    await dao.save(
      category: MemoryCategory.goal,
      text: 'Read every morning',
      enabled: false,
    );
    await coach.send('Suggest a routine');
    final messages = ai.calls.single;
    expect(
      messages.map((m) => m.content).join(),
      contains('Prefer evening walks'),
    );
    expect(
      messages.map((m) => m.content).join(),
      isNot(contains('Read every morning')),
    );
    expect(messages[1].role, AiRole.user);
    expect(await saved(), ['Suggest a routine']);
    await ai.reply.close();
    await _flush();
  });
}
