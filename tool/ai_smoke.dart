import 'dart:io';

import 'package:aurenmax/features/ai/data/ollama_provider.dart';
import 'package:aurenmax/features/ai/domain/ai_provider.dart';
import 'package:http/http.dart' as http;

/// Dev check against the Ollama on this computer:
/// dart run tool/ai_smoke.dart
Future<void> main() async {
  final client = http.Client();
  final provider = OllamaProvider(
    baseUrl: Uri.parse('http://127.0.0.1:11434'),
    model: 'qwen3:8b',
    client: client,
  );
  final watch = Stopwatch()..start();
  try {
    await for (final piece in provider.chat(const [
      AiMessage(AiRole.user, 'One short friendly sentence about water.'),
    ])) {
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
