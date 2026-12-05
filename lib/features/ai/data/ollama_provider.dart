import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/ai_provider.dart';
import '../domain/ollama_rules.dart';

/// Development provider: streams replies from Ollama's /api/chat (one JSON
/// object per line). Pure Dart, so tool/ai_smoke.dart can run it too.
class OllamaProvider implements AiProvider {
  static const maxReplyTokens = 400;

  final Uri baseUrl;
  final String model;
  final http.Client client;

  /// Loading a model on a laptop CPU can be slow.
  final Duration firstResponseTimeout;
  final Duration idleTimeout;

  OllamaProvider({
    required this.baseUrl,
    required this.model,
    required this.client,
    this.firstResponseTimeout = const Duration(minutes: 3),
    this.idleTimeout = const Duration(seconds: 60),
  });

  @override
  String get name => 'Ollama ($model)';

  @override
  Stream<String> chat(
    List<AiMessage> messages, {
    Map<String, Object>? jsonSchema,
  }) => Stream.multi((out) {
    final abort = Completer<void>();
    final subscription = _chat(
      messages,
      jsonSchema,
      abort.future,
    ).listen(out.addSync, onError: out.addErrorSync, onDone: out.closeSync);
    out.onPause = subscription.pause;
    out.onResume = subscription.resume;
    out.onCancel = () {
      final stopped = subscription.cancel();
      if (!abort.isCompleted) abort.complete();
      return stopped;
    };
  });

  Stream<String> _chat(
    List<AiMessage> messages,
    Map<String, Object>? jsonSchema,
    Future<void> abort,
  ) async* {
    if (ollamaConfigProblem(baseUrl, model) != null) {
      throw const AiException(
        AiFailure.unavailable,
        'invalid development configuration',
      );
    }
    final request =
        http.AbortableRequest(
            'POST',
            baseUrl.resolve('/api/chat'),
            abortTrigger: abort,
          )
          ..followRedirects = false
          ..headers['content-type'] = 'application/json'
          ..body = jsonEncode({
            'model': model,
            'stream': true,
            'think': false,
            'format': ?jsonSchema,
            // Stops a model that gets stuck repeating itself.
            'options': {'num_predict': maxReplyTokens},
            'messages': [
              for (final m in messages)
                {'role': m.role.name, 'content': m.content},
            ],
          });

    try {
      final response = await client.send(request).timeout(firstResponseTimeout);
      if (response.statusCode != 200) {
        await response.stream.drain<void>().timeout(idleTimeout);
        throw AiException(
          response.statusCode == 404
              ? AiFailure.modelMissing
              : AiFailure.badResponse,
          'HTTP ${response.statusCode}',
        );
      }

      final lines = const LineSplitter().bind(
        utf8.decoder.bind(response.stream.timeout(idleTimeout)),
      );
      await for (final line in lines) {
        if (line.trim().isEmpty) continue;
        final chunk = _parse(line);
        if (chunk.text.isNotEmpty) yield chunk.text;
        if (chunk.done) return;
      }
      throw const AiException(AiFailure.badResponse, 'reply ended early');
    } on http.RequestAbortedException {
      return;
    } on TimeoutException {
      throw const AiException(AiFailure.timeout, 'no answer in time');
    } on http.ClientException {
      throw const AiException(AiFailure.unavailable, 'connection failed');
    } on FormatException {
      throw const AiException(AiFailure.badResponse, 'invalid response format');
    }
  }

  ({String text, bool done}) _parse(String line) {
    final Object? json = jsonDecode(line);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('not a JSON object');
    }
    if (json['error'] != null) {
      throw const AiException(AiFailure.badResponse, 'model returned an error');
    }
    final message = json['message'];
    final content = message is Map ? message['content'] : null;
    return (text: content is String ? content : '', done: json['done'] == true);
  }
}
