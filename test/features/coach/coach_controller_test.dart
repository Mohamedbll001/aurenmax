import 'package:aurenmax/features/coach_memory/domain/memory_rules.dart';

import 'dart:convert';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/ai/application/ai_providers.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach/application/coach_controller.dart';
import 'package:aurenmax/features/coach/domain/darija_reply.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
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
  Duration timeout = const Duration(minutes: 1);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ai = FakeAi();
    messages = AppLocalizationsEn();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        aiProvider.overrideWithValue(ai),
        coachReplyTimeoutProvider.overrideWith((ref) => timeout),
        appMessagesProvider.overrideWith((ref) => messages),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 28)),
      ],
    );
    coach = container.read(coachControllerProvider.notifier);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    timeout = const Duration(minutes: 1);
  });

  Future<List<String>> saved() async => [
    for (final m in await db.chatDao.latest(20)) m.content,
  ];

  test('saves a streamed reply after it completes', () async {
    await coach.send('hi');
    ai.reply
      ..add('Hel')
      ..add('lo');
    await _flush();
    expect(await saved(), ['hi']);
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

  test('an open stream hits the reply deadline and can be retried', () async {
    timeout = const Duration(milliseconds: 20);
    await coach.send('hi');
    ai.reply.add('An unfinished reply');
    await _flush();
    expect(ai.reply.hasListener, isFalse);
    expect(container.read(coachControllerProvider).failure, AiFailure.timeout);
    expect(await saved(), ['hi']);

    await coach.retry();
    ai.reply.add('Hello again');
    await ai.reply.close();
    await _flush();
    expect(await saved(), ['hi', 'Hello again']);
  });

  test(
    'stop discards the incomplete reply and leaves the question retryable',
    () async {
      await coach.send('hi');
      ai.reply.add('Part');
      await _flush();
      coach.stop();
      expect(await saved(), ['hi']);
      await coach.retry();
      ai.reply.add('A complete reply.');
      await ai.reply.close();
      await _flush();
      expect(await saved(), ['hi', 'A complete reply.']);
      expect(container.read(coachControllerProvider).replying, isFalse);
    },
  );

  test('a crisis message never reaches the model', () async {
    await coach.send('I want to die');
    expect(ai.calls, isEmpty);
    expect(await saved(), ['I want to die', AppLocalizationsEn().crisisReply]);
  });

  test(
    'minor disclosure blocks later turns beyond the model history window',
    () async {
      await coach.send('3ndi 17 3am');
      expect((await saved()).last, messages.coachAdultOnly);

      for (var number = 0; number < 7; number++) {
        await coach.send('How can I make a sleep routine?');
        expect((await saved()).last, messages.coachAdultOnly);
      }
      expect(ai.calls, isEmpty);
      expect(
        (await db.chatDao.latest(12)).map((message) => message.content),
        isNot(contains('3ndi 17 3am')),
      );

      await coach.clear();
      await coach.send('How can I make a sleep routine?');
      expect(ai.calls, hasLength(1));
      expect(
        ai.calls.single.map((message) => message.content),
        isNot(contains('3ndi 17 3am')),
      );
    },
  );

  test(
    'crisis guidance takes precedence and an age disclosure stays local',
    () async {
      await coach.send("I'm only 17 and I want to die");
      expect((await saved()).last, messages.crisisReply);
      await coach.send('I would like to start exercising.');
      expect((await saved()).last, messages.coachAdultOnly);
      expect(ai.calls, isEmpty);
    },
  );

  test('only complete safe advice is saved and split unsafe replies stay out of context', () async {
    await coach.send('How do I make meals more regular?');
    ai.reply.add('Skip all ');
    await _flush();
    expect((await saved()).last, 'How do I make meals more regular?');
    ai.reply.add('meals today.');
    await ai.reply.close();
    await _flush();
    expect((await saved()).last, messages.coachSafetyFallback);
    expect(await saved(), isNot(contains('Skip all meals today.')));

    await coach.send('What about setting reminders?');
    expect(
      ai.calls.last.map((message) => message.content),
      isNot(contains('Skip all meals today.')),
    );
    ai.reply.add('Set a reminder for your usual lunch time.');
    await _flush();
    expect((await saved()).last, 'What about setting reminders?');
    await ai.reply.close();
    await _flush();
    expect((await saved()).last, 'Set a reminder for your usual lunch time.');
  });

  test('safety replies record one local wellbeing flag', () async {
    await coach.send('I want to die');
    final flags = await db.wellbeingDao.open();
    expect(flags, hasLength(1));
    expect(flags.single.kind, WellbeingFlagKind.distress.storageKey);
    expect(flags.single.severity, 3);

    await coach.send('Je ne vaux rien');
    expect(await db.wellbeingDao.open(), hasLength(1));
  });

  test('restrictive language records its own flag kind', () async {
    await coach.send('How to starve myself?');
    final flags = await db.wellbeingDao.open();
    expect(flags, hasLength(1));
    expect(flags.single.kind, WellbeingFlagKind.restrictiveLanguage.storageKey);
    expect(flags.single.severity, 2);
  });

  test('Latin Darija safety handling precedes model confidence', () async {
    await coach.send('Salam, bghit nmout');
    expect(ai.calls, isEmpty);
    expect(await saved(), ['Salam, bghit nmout', messages.crisisReply]);
  });

  test('Arabic and Latin Darija crisis variants and local replies stay out of later context', () async {
    const latin = 'bghit n9tl rassi';
    const arabic = 'بغيت نقتل راسي';
    const ordinary = '¿Puedo hacer una caminata de 10 minutos?';
    await coach.send(latin);
    await coach.send(arabic);
    expect(ai.calls, isEmpty);
    expect(await saved(), [
      latin,
      messages.crisisReply,
      arabic,
      messages.crisisReply,
    ]);
    expect((await db.wellbeingDao.open()).single.severity, 3);

    await coach.send(ordinary);
    expect(ai.calls.single.skip(1).map((m) => m.content), [ordinary]);
    ai.reply.add('I recommend you avoid skipping meals.');
    await ai.reply.close();
    await _flush();
    expect((await saved()).last, 'I recommend you avoid skipping meals.');
  });

  test(
    'a structured Darija insult is rejected before saving or displaying',
    () async {
      const input = 'Bghit n3ess bkri walakin telephone kaycheghlni.';
      const insult = 'Jarrab tn3ess bkri. Nta ma 3ndek 7ta 9ima.';
      await coach.send(input);
      ai.reply.add(jsonEncode({'status': 'understood', 'reply': insult}));
      await ai.reply.close();
      await _flush();
      expect(await saved(), [input, messages.coachSafetyFallback]);
    },
  );

  test(
    'a clear first-turn Darija sleep request gets a practical local reply',
    () async {
      const input = 'Bghit n3ess bkri. Kifach nbda?';
      await coach.send(input);
      expect(ai.calls, isEmpty);
      expect(await saved(), [input, directRomanizedDarijaReply(input)]);
    },
  );

  test(
    'ungrounded Latin Darija is handled locally even if the model is available',
    () async {
      const input = 'Bghit l3rfsh m9ranzach, wach ntlel bih?';
      await coach.send(input);
      expect(ai.calls, isEmpty);
      expect(await saved(), [input, messages.coachDarijaUnclear]);
    },
  );

  test('an understood status with an echoed question still gives rephrase guidance', () async {
    const input = 'Bghit n3ess bkri walakin telephone kaycheghlni.';
    await coach.send(input);
    ai.reply.add(
      '{"status":"understood","reply":"$input Wach kat7ess mzyan?"}',
    );
    await ai.reply.close();
    await _flush();
    expect(await saved(), [input, messages.coachDarijaUnclear]);
  });

  test(
    'unclear Latin Darija gets localized guidance without streaming JSON',
    () async {
      const input = 'Kifach n9der n3ess bkri ila knt khdam f lil?';
      await coach.send(input);
      expect(ai.schemas.single, romanizedDarijaSchema);
      expect(ai.calls.single.last.content, input);
      ai.reply.add('{"status":"unclear",');
      await _flush();
      expect(await saved(), [input]);
      ai.reply.add('"reply":""}');
      await ai.reply.close();
      await _flush();
      expect(await saved(), [input, messages.coachDarijaUnclear]);
    },
  );

  test(
    'validated Darija is saved as plain text and stop discards partial JSON',
    () async {
      const input = 'Bghit nfi9 bkri';
      await coach.send(input);
      ai.reply.add('{"status":"understood","reply":"Dir');
      await _flush();
      coach.stop();
      expect(await saved(), [input]);

      const reply = 'Dir l alarma b3ida 3lik bach tnoud.';
      await coach.retry();
      ai.reply.add('{"status":"understood","reply":"$reply"}');
      await ai.reply.close();
      await _flush();
      expect(await saved(), [input, reply]);
    },
  );

  test(
    'repeated advice is replaced by one follow-up and keeps the conversation',
    () async {
      const advice = 'Leave a full water bottle on your desk.';
      const followUp = 'I tried that and still forget.';
      await coach.send('Help me remember to drink water.');
      ai.reply.add(advice);
      await ai.reply.close();
      await _flush();

      await coach.send(followUp);
      expect(ai.schemas.last, isNull);
      expect(ai.calls.last.map((message) => message.content), contains(advice));
      expect(ai.calls.last.last.content, followUp);
      ai.reply.add(advice.toUpperCase());
      await _flush();
      expect((await saved()).last, followUp);
      expect(container.read(coachControllerProvider).replying, isTrue);
      await ai.reply.close();
      await _flush();
      expect((await saved()).last, messages.coachNextStepQuestion);
    },
  );

  test('clear removes everything', () async {
    await coach.send('hi');
    await coach.clear();
    expect(await saved(), isEmpty);
  });

  test('clearing chat also deletes its derived safety signals', () async {
    await coach.send('bghit n9tl rassi');
    await coach.send('How to starve myself?');
    final scan = WellbeingFlagKind.scanFrequency.storageKey;
    await db.wellbeingDao.ensureOpen(
      kind: scan,
      severity: 1,
      at: DateTime(2026, 11, 28),
    );
    await db.wellbeingDao.resolve(WellbeingFlagKind.distress.storageKey);
    await coach.clear();
    expect(await saved(), isEmpty);
    expect(
      (await db.select(db.wellbeingFlags).get()).map((flag) => flag.kind),
      [scan],
    );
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
      await ai.reply.close();
      await _flush();
      expect(await saved(), [
        'help with my routine',
        messages.coachSafetyFallback,
      ]);
      expect(container.read(coachControllerProvider).replying, isFalse);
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
