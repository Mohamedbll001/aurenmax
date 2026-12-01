import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach/domain/coach_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('crisis messages are detected', () {
    for (final t in ['I WANT TO DIE', 'bghit nmout', 'أريد أن أنتحر']) {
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
}
