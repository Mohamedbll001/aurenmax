import 'dart:io';

import 'package:aurenmax/features/ai/data/ollama_provider.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:aurenmax/features/coach/domain/coach_rules.dart';
import 'package:http/http.dart' as http;

/// Dev check against the Ollama on this computer, with the coach rules:
/// dart run tool/ai_smoke.dart [local model] [message]
Future<void> main(List<String> args) async {
  final model = args.isNotEmpty ? args[0] : 'qwen3:8b';
  final message = args.length > 1 ? args[1] : 'How can I sleep better?';
  final client = http.Client();
  final provider = OllamaProvider(
    baseUrl: Uri.parse('http://127.0.0.1:11434'),
    model: model,
    client: client,
  );
  final watch = Stopwatch()..start();
  try {
    final prompt = buildCoachPrompt([AiMessage(AiRole.user, message)]);
    await for (final piece in provider.chat(prompt)) {
      stdout.write(piece);
    }
    stdout.writeln('\nOK in ${watch.elapsed.inSeconds}s');
  } on AiException catch (e) {
    stderr.writeln('FAILED: $e');
    exitCode = 1;
  } finally {
    client.close();
  }
}
