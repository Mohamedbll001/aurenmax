import 'dart:io';

import 'package:aurenmax/features/ai/data/ollama_provider.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach/domain/coach_rules.dart';
import 'package:http/io_client.dart';

/// Dev check against the Ollama on this computer, with the coach rules:
/// dart run tool/ai_smoke.dart [local model]
Future<void> main(List<String> args) async {
  final model = args.isNotEmpty ? args[0] : 'qwen3:8b';
  const message = 'How can I sleep better?';
  final client = IOClient(HttpClient()..findProxy = (_) => 'DIRECT');
  final provider = OllamaProvider(
    baseUrl: Uri.parse('http://127.0.0.1:11434'),
    model: model,
    client: client,
  );
  final watch = Stopwatch()..start();
  try {
    final prompt = buildCoachPrompt([AiMessage(AiRole.user, message)]);
    var chunks = 0;
    await for (final _ in provider.chat(prompt)) {
      chunks++;
    }
    stdout.writeln('OK in ${watch.elapsed.inSeconds}s ($chunks chunks)');
  } on AiException catch (e) {
    stderr.writeln('FAILED: ${e.failure.name}');
    exitCode = 1;
  } finally {
    client.close();
  }
}
