import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../data/ollama_provider.dart';
import '../domain/ai_provider.dart';
import '../domain/ollama_rules.dart';

/// 10.0.2.2 is the host computer, seen from the Android emulator.
/// Change with --dart-define=OLLAMA_URL=... and OLLAMA_MODEL=...
const _ollamaUrl = String.fromEnvironment(
  'OLLAMA_URL',
  defaultValue: 'http://10.0.2.2:11434',
);
const _ollamaModel = String.fromEnvironment(
  'OLLAMA_MODEL',
  defaultValue: 'qwen3:1.7b',
);

const _replyTimeoutSeconds = int.fromEnvironment(
  'COACH_TIMEOUT_SECONDS',
  defaultValue: 60,
);

final coachReplyTimeoutProvider = Provider<Duration>(
  (ref) => Duration(seconds: _replyTimeoutSeconds.clamp(10, 180)),
);

final aiHttpClientProvider = Provider<http.Client>((ref) {
  final client = IOClient(HttpClient()..findProxy = (_) => 'DIRECT');
  ref.onDispose(client.close);
  return client;
});

/// The UI depends only on [AiProvider]. Ollama exists in debug builds only.
final aiProvider = Provider<AiProvider>((ref) {
  if (!kDebugMode) {
    return const UnavailableAiProvider('No AI provider in this build yet.');
  }
  final url = Uri.tryParse(_ollamaUrl);
  if (url == null) {
    return const UnavailableAiProvider('OLLAMA_URL is not a valid URL.');
  }
  final problem = ollamaConfigProblem(url, _ollamaModel);
  if (problem != null) return UnavailableAiProvider(problem);
  return OllamaProvider(
    baseUrl: url,
    model: _ollamaModel,
    client: ref.watch(aiHttpClientProvider),
    firstResponseTimeout: ref.watch(coachReplyTimeoutProvider),
  );
});
