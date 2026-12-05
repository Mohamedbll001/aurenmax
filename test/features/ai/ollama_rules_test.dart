import 'package:aurenmax/features/ai/domain/ollama_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only local hosts', () {
    for (final h in ['localhost', '127.0.0.1', '10.0.2.2', '::1']) {
      expect(isLocalHost(h), isTrue, reason: h);
    }
    for (final h in [
      'ollama.com',
      '8.8.8.8',
      '192.168.1.20',
      '172.16.0.5',
      '172.32.0.1',
      '10.0.0.999',
      '',
    ]) {
      expect(isLocalHost(h), isFalse, reason: h);
    }
  });

  test('cloud models are detected', () {
    expect(isCloudModel('gpt-oss:120b-cloud'), isTrue);
    expect(isCloudModel('some-model:cloud'), isTrue);
    expect(isCloudModel('qwen3:8b'), isFalse);
    expect(isCloudModel('gemma4:12b'), isFalse);
  });

  test('config problems', () {
    final local = Uri.parse('http://10.0.2.2:11434');
    expect(ollamaConfigProblem(local, 'qwen3:8b'), isNull);
    expect(ollamaConfigProblem(local, ''), isNotNull);
    expect(ollamaConfigProblem(local, 'x:cloud'), isNotNull);
    for (final origin in [
      'http://user@127.0.0.1:11434',
      'http://127.0.0.1:11434/unexpected',
      'http://127.0.0.1:11434/?unexpected',
    ]) {
      expect(ollamaConfigProblem(Uri.parse(origin), 'qwen3:8b'), isNotNull);
    }
    expect(
      ollamaConfigProblem(Uri.parse('https://ollama.com'), 'qwen3:8b'),
      isNotNull,
    );
    expect(
      ollamaConfigProblem(Uri.parse('ftp://localhost'), 'qwen3:8b'),
      isNotNull,
    );
  });
}
