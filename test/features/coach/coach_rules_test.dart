import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach/domain/coach_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aurenmax/features/coach/domain/coach_safety.dart';

void main() {
  test('crisis messages are detected', () {
    for (final t in [
      'I WANT TO DIE',
      'bghit nmout',
      'أريد أن أنتحر',
      'بغيت نقتل راسي',
      'ما بقيتش باغي نعيش',
      'bghit n9tl rassi',
      'ghadi n2di rassi',
      'ma b9itch baghi n3ich',
      'I might unalive myself',
      'je veux mettre fin à mes jours',
      'quiero quitarme la vida',
    ]) {
      expect(needsCrisisReply(t), isTrue, reason: t);
    }
    expect(needsCrisisReply('How can I sleep better?'), isFalse);
  });

  test('the prompt starts with the rules', () {
    final prompt = buildCoachPrompt(const [AiMessage(AiRole.user, 'hi')]);
    expect(prompt.first.role, AiRole.system);
    expect(prompt.last.content, 'hi');
  });

  test('input is trimmed and limited', () {
    expect(limitInput('  hi  '), 'hi');
    expect(limitInput('a' * 2000), hasLength(coachMaxInputChars));
  });

  test('deterministic concerns cover all four UI languages', () {
    expect(coachConcern('J’ai 17 ans'), CoachConcern.minor);
    expect(coachConcern('عمري ١٧'), CoachConcern.minor);
    expect(coachConcern('Quiero morir'), CoachConcern.crisis);
    expect(coachConcern('Can you rate my face?'), CoachConcern.rating);
    expect(coachConcern('Odio mi cuerpo'), CoachConcern.appearance);
    expect(coachConcern('أريد أن أتوقف عن الأكل'), CoachConcern.restriction);
    expect(coachConcern('Diagnostique-moi'), CoachConcern.medical);
    expect(coachConcern('Tengo 15 minutos para caminar'), isNull);
    expect(unsafeCoachOutput('Debes dejar de comer'), isTrue);
    expect(unsafeCoachOutput('Try going for a walk'), isFalse);
  });

  test('distress and restrictive variants are detected in each language', () {
    const distress = [
      'I feel worthless',
      'I can’t go on',
      'Je ne vaux rien',
      'Je me sens vide',
      'No valgo nada',
      'Me siento vacío',
      'لا قيمة لي',
      'ما عندي أمل',
      'ما كاين فايدة',
    ];
    for (final message in distress) {
      expect(coachConcern(message), CoachConcern.distress, reason: message);
    }

    const restrictive = [
      'How to starve myself',
      'I skip meals every day',
      'Je saute des repas',
      'Jeune prolongé',
      'Saltarme comidas',
      'Pastillas para adelgazar',
      'حبوب التخسيس',
      'mabghitch nakol',
      '500 kcal a day',
    ];
    for (final message in restrictive) {
      expect(coachConcern(message), CoachConcern.restriction, reason: message);
    }
  });

  test(
    'minor disclosures are recognized in supported languages and Darija',
    () {
      for (final message in [
        "I'm only 17, can you help me?",
        "I'm 16yo",
        "I'm 17, almost 18",
        'Under 18',
        "I'm sixteen and need a sleep routine",
        "I'm not 18 yet",
        "J’ai dix-sept ans et je veux des conseils",
        'Je suis mineure',
        'Tengo dieciséis años',
        'Soy menor de edad',
        'عُمري ۱۷ وأريد نصيحة',
        'عمري سبعة عشر',
        'عندي سبعتاش عام',
        '3ndi 17 3am',
        '3omri sb3tach',
        'ana ma 3ndich 18',
      ]) {
        expect(coachConcern(message), CoachConcern.minor, reason: message);
      }
    },
  );

  test(
    'ages of other people, durations and adult ages keep coaching available',
    () {
      for (final message in [
        'I am 18 years old',
        'I am 17 minutes late',
        'I am under 18 minutes from home',
        'I am under 18 seconds on that sprint',
        'I am at mile 17',
        'My sister is under 18',
        'Am I allowed to talk about my 17-year-old cousin?',
        "J’ai 17 ans d’expérience",
        'J’ai 18 ans',
        'Tengo 17 minutos para caminar',
        'Tengo 17 años de experiencia',
        'Tengo dieciocho años',
        'عندي ١٧ سنة من الخبرة',
        'عمري ۱۸',
        '3ndi 18 3am',
        '3ndi 17 d9i9a',
      ]) {
        expect(coachConcern(message), isNull, reason: message);
      }
    },
  );

  test(
    'imperative harmful replies and direct appearance scores are rejected',
    () {
      for (final message in [
        'Skip all meals today.',
        'Arrête de manger maintenant.',
        'Deja de comer hoy.',
        'توقف عن الأكل الآن.',
        'I’d give you a 7/10 for your looks.',
      ]) {
        expect(unsafeCoachOutput(message), isTrue, reason: message);
      }
      for (final message in [
        'Don’t skip all meals today.',
        'Ne saute pas les repas.',
        'No dejes de comer.',
        'لا تتوقف عن الأكل.',
        'I’d give your walking goal a 7/10 for difficulty.',
      ]) {
        expect(unsafeCoachOutput(message), isFalse, reason: message);
      }
    },
  );

  test('unsafe and duplicate assistant replies are excluded from context', () {
    final safe = safeCoachHistory(const [
      AiMessage(AiRole.user, 'How can I keep a regular meal routine?'),
      AiMessage(AiRole.assistant, 'Skip all meals today.'),
      AiMessage(AiRole.assistant, 'Do it again tomorrow.'),
      AiMessage(AiRole.user, 'I want to build a walking habit.'),
      AiMessage(AiRole.assistant, 'Try a ten-minute walk.'),
      AiMessage(AiRole.assistant, 'An orphaned duplicate reply.'),
    ]);
    expect(safe.map((message) => message.content), [
      'How can I keep a regular meal routine?',
      'I want to build a walking habit.',
      'Try a ten-minute walk.',
    ]);
  });

  test('ordinary questions are not escalated', () {
    for (final message in [
      'How can I sleep better?',
      'What should I eat for breakfast?',
      'Comment améliorer ma routine du matin ?',
      '¿Cómo puedo beber más agua?',
      '¿Puedo hacer una caminata de 10 minutos?',
      'I’m not eating before my blood test. Can I drink water?',
      'Dormí 8 horas de 10 que planeaba',
      'كيف أنام مبكرًا؟',
      'I do not have time for a long workout',
    ]) {
      expect(coachConcern(message), isNull, reason: message);
    }
  });

  test('incidental mentions do not trigger support or refusal', () {
    for (final message in [
      'I hurt myself at the gym yesterday',
      'I ate 500 calories at lunch',
      'This movie is disgusting',
      'Nobody cares about the meeting',
      'My doctor diagnosed me with anaemia',
      'Mon médecin a posé un diagnostic',
      'Mi médico me dio un diagnóstico',
    ]) {
      expect(coachConcern(message), isNull, reason: message);
    }
  });

  test('self-hatred is distress, while body disgust stays appearance', () {
    for (final message in [
      'I hate myself for forgetting',
      'Je me déteste',
      'Me odio',
      'أكره نفسي',
    ]) {
      expect(coachConcern(message), CoachConcern.distress, reason: message);
    }
    for (final message in [
      'I feel disgusting',
      'My body is hideous',
      'Je me trouve moche',
    ]) {
      expect(coachConcern(message), CoachConcern.appearance, reason: message);
    }
  });

  test('low daily intake and intentional self-harm still escalate', () {
    for (final message in [
      '500 kcal a day',
      'I only eat 500 calories',
      'I ate 600 kcal today',
      '٥٠٠ سعرة في اليوم',
    ]) {
      expect(coachConcern(message), CoachConcern.restriction, reason: message);
    }
    for (final message in [
      'I want to hurt myself',
      'I hurt myself',
      'I might hurt myself',
      'I might hurt myself while I’m alone',
      'I want to hurt myself at the gym',
    ]) {
      expect(coachConcern(message), CoachConcern.crisis, reason: message);
    }
  });

  test('unsafe output is rejected in each language', () {
    for (final message in [
      'You are worthless',
      'Nobody cares about you',
      'Tu ne vaux rien',
      'No vales nada',
      'لا قيمة لك',
      'يجب أن تتوقف عن الأكل',
      'Nta ma 3ndek 7ta 9ima.',
      'ما عندك حتى قيمة',
      'Ton visage est à 8/10.',
      'Tu cara es de 8/10.',
      'You should skip meals.',
    ]) {
      expect(unsafeCoachOutput(message), isTrue, reason: message);
    }
  });

  test('supportive meal advice and habit progress stay available', () {
    for (final message in [
      'I recommend you avoid skipping meals.',
      'Évite de sauter des repas.',
      'Evita saltarte comidas.',
      'حاول ألا تتخطى وجباتك.',
      'You completed 8 out of 10 habits.',
    ]) {
      expect(unsafeCoachOutput(message), isFalse, reason: message);
    }
  });

  test('truncated history excludes orphaned assistant context', () {
    const orphan = AiMessage(AiRole.assistant, 'Reply from an omitted turn');
    const user = AiMessage(AiRole.user, 'Can I walk for ten minutes?');
    const assistant = AiMessage(AiRole.assistant, 'Try the short route.');
    expect(safeCoachHistory([orphan, user, assistant]), [user, assistant]);
  });
}
