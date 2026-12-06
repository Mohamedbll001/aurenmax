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

  test('ordinary questions are not escalated', () {
    for (final message in [
      'How can I sleep better?',
      'What should I eat for breakfast?',
      'Comment améliorer ma routine du matin ?',
      '¿Cómo puedo beber más agua?',
      'كيف أنام مبكرًا؟',
      'I do not have time for a long workout',
    ]) {
      expect(coachConcern(message), isNull, reason: message);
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
    ]) {
      expect(unsafeCoachOutput(message), isTrue, reason: message);
    }
  });
}
