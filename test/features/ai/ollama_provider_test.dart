import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:aurenmax/features/ai/data/ollama_provider.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _messages = [AiMessage(AiRole.user, 'hi')];

OllamaProvider _provider(http.Client client) => OllamaProvider(
  baseUrl: Uri.parse('http://localhost:11434'),
  model: 'qwen3:8b',
  client: client,
  idleTimeout: const Duration(milliseconds: 200),
);

/// Sends [body] in small byte chunks, which also splits UTF-8 characters.
http.Client _replying(String body, {int status = 200}) {
  final bytes = utf8.encode(body);
  return MockClient.streaming(
    (request, _) async => http.StreamedResponse(
      Stream<List<int>>.fromIterable([
        for (var i = 0; i < bytes.length; i += 7)
          bytes.sublist(i, min(i + 7, bytes.length)),
      ]),
      status,
    ),
  );
}

String _line(String content, {bool done = false}) =>
    '${jsonEncode({
      'message': {'role': 'assistant', 'content': content},
      'done': done,
    })}\n';

Matcher _fails(AiFailure failure) =>
    throwsA(isA<AiException>().having((e) => e.failure, 'failure', failure));

void main() {
  test('streams the reply in pieces', () async {
    final client = _replying(
      _line('Salam ') + _line('مرحبا') + _line('', done: true),
    );
    expect(await _provider(client).chat(_messages).toList(), [
      'Salam ',
      'مرحبا',
    ]);
  });

  test('sends the model, the messages and think off', () async {
    Map<String, dynamic>? sent;
    final client = MockClient.streaming((request, body) async {
      expect(request.url.path, '/api/chat');
      expect(request.followRedirects, isFalse);
      sent = jsonDecode(await body.bytesToString()) as Map<String, dynamic>;
      return http.StreamedResponse(
        Stream.value(utf8.encode(_line('ok', done: true))),
        200,
      );
    });
    await _provider(client).chat(_messages).drain<void>();
    expect(sent!['model'], 'qwen3:8b');
    expect(sent!['think'], false);
    expect(sent!['options'], {'num_predict': OllamaProvider.maxReplyTokens});
    expect(sent!['messages'], [
      {'role': 'user', 'content': 'hi'},
    ]);
  });

  test('404 means the model is missing', () {
    final client = _replying('{"error":"model not found"}', status: 404);
    expect(
      _provider(client).chat(_messages).toList(),
      _fails(AiFailure.modelMissing),
    );
  });

  test('error line, broken JSON and early end are bad responses', () async {
    for (final body in ['{"error":"boom"}\n', 'oops\n', _line('half')]) {
      await expectLater(
        _provider(_replying(body)).chat(_messages).toList(),
        _fails(AiFailure.badResponse),
      );
    }
  });

  test('no connection means unavailable', () {
    final client = MockClient.streaming(
      (request, _) async => throw http.ClientException('refused'),
    );
    expect(
      _provider(client).chat(_messages).toList(),
      _fails(AiFailure.unavailable),
    );
  });

  test('a silent reply times out', () {
    final silent = StreamController<List<int>>();
    final client = MockClient.streaming(
      (request, _) async => http.StreamedResponse(silent.stream, 200),
    );
    expect(
      _provider(client).chat(_messages).toList(),
      _fails(AiFailure.timeout),
    );
  });

  test('the unavailable provider fails clearly', () {
    expect(
      const UnavailableAiProvider('none').chat(_messages).toList(),
      _fails(AiFailure.unavailable),
    );
  });

  test(
    'sends a JSON schema and aborts a cancelled transport request',
    () async {
      const schema = {'type': 'object'};
      final started = Completer<void>();
      final aborted = Completer<void>();
      final client = MockClient.streaming((request, body) async {
        final options =
            jsonDecode(await body.bytesToString()) as Map<String, dynamic>;
        expect(options['format'], schema);
        started.complete();
        await (request as http.AbortableRequest).abortTrigger;
        aborted.complete();
        throw http.RequestAbortedException();
      });
      final subscription = _provider(client)
          .chat(_messages, jsonSchema: schema)
          .listen((_) {});
      await started.future;
      await subscription.cancel().timeout(const Duration(seconds: 1));
      await aborted.future.timeout(const Duration(seconds: 1));
    },
  );
}
