import 'dart:convert';

import 'package:aurenmax/features/coach/domain/darija_reply.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects Latin-letter Darija without treating numbers as language', () {
    for (final text in [
      'Kifach n9der n3ess bkri?',
      'Bghit chi routine facile',
      'Salam 3likom',
      'Kayn chi haja n9der ndir daba?',
      'Kanensa nchreb lma f sbah',
    ]) {
      expect(looksLikeRomanizedDarija(text), isTrue, reason: text);
    }
    for (final text in [
      'Salam, I sleep 7 hours but wake up at 5 am',
      'Comment mieux dormir avec 5 minutes de préparation ?',
      'كيف يمكنني أن أنام مبكرًا؟',
      '¿Cómo puedo dormir mejor?',
      'I want to wash my face',
    ]) {
      expect(looksLikeRomanizedDarija(text), isFalse, reason: text);
    }
  });

  test('accepts only short, structured replies with signs of Latin Darija', () {
    const input = 'Bghit n3ess bkri. Kifach nbda?';
    const answer = 'Jarrab t7et telephone b3id 3lik 9bel ma tn3ess.';
    String wire(String status, String reply) =>
        jsonEncode({'status': status, 'reply': reply});
    String? read(String response) =>
        readRomanizedDarijaReply(response, input: input);

    expect(read(wire('understood', answer)), answer);
    expect(read(wire('unclear', answer)), isNull);
    expect(read(wire('understood', 'Try sleeping earlier.')), isNull);
    expect(read(wire('understood', 'حاول النوم مبكرًا.')), isNull);
    expect(read(wire('understood', 'dir ' * 120)), isNull);
    expect(read('{"status":"understood","reply"'), isNull);
    expect(read(wire('understood', '$input $answer')), isNull);
    expect(read(wire('understood', '$answer $answer')), isNull);
    expect(
      read(
        wire(
          'understood',
          'N3ess bkri 3dak 7da lftor. Dir kas d lma 7da lftor bach ttfeker tchreb.',
        ),
      ),
      isNull,
    );
    expect(
      read(
        wire(
          'understood',
          'Dir 3l3r 7a3m n7a3m 3l3r 7a3m n7a3m 3l3r 7a3m n7a3m.',
        ),
      ),
      isNull,
    );
  });

  test(
    'intent check distinguishes an answerable request from unclear text',
    () {
      expect(
        hasRomanizedDarijaIntent('Bghit n3ess bkri', hasConversation: false),
        isTrue,
      );
      expect(
        hasRomanizedDarijaIntent(
          'Bghit l3rfsh m9ranzach, wach ntlel bih?',
          hasConversation: false,
        ),
        isFalse,
      );
      const followUp = 'Jarrabt hadchi walakin ma nfa3nich';
      expect(
        hasRomanizedDarijaIntent(followUp, hasConversation: false),
        isFalse,
      );
      expect(hasRomanizedDarijaIntent(followUp, hasConversation: true), isTrue);
    },
  );

  test('built-in replies cover only explicit sleep and water requests', () {
    expect(
      directRomanizedDarijaReply('Bghit n3ess bkri. Kifach nbda?'),
      contains('telephone'),
    );
    expect(
      directRomanizedDarijaReply(
        'Kanensa nchreb lma ila knt khdam. Chno ndir?',
      ),
      contains('lma'),
    );
    expect(
      directRomanizedDarijaReply('Bghit n3ess bkri ila knt khdam f lil'),
      isNull,
    );
    expect(directRomanizedDarijaReply('Bghit l3rfsh m9ranzach'), isNull);
  });
}
