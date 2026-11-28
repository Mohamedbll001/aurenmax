/// Privacy rules for the development provider: user text stays on our own
/// machines.
library;

/// Loopback and private network addresses only.
bool isLocalHost(String host) {
  if (host == 'localhost') return true;
  final parts = host.split('.');
  if (parts.length != 4) return false;
  final n = [for (final p in parts) int.tryParse(p) ?? -1];
  if (n.any((v) => v < 0 || v > 255)) return false;
  return n[0] == 127 ||
      n[0] == 10 ||
      (n[0] == 192 && n[1] == 168) ||
      (n[0] == 172 && n[1] >= 16 && n[1] <= 31);
}

/// Ollama cloud models ("name:cloud", "name:120b-cloud") run on remote servers.
bool isCloudModel(String model) {
  final tag = model.trim().toLowerCase().split(':').last;
  return tag == 'cloud' || tag.endsWith('-cloud');
}

/// Null means the setup is allowed.
String? ollamaConfigProblem(Uri url, String model) {
  if (url.scheme != 'http' && url.scheme != 'https') {
    return 'The Ollama URL must start with http or https.';
  }
  if (!isLocalHost(url.host)) return 'Ollama must be on a local address.';
  if (model.trim().isEmpty) return 'No model name.';
  if (isCloudModel(model)) return 'Cloud models are not allowed.';
  return null;
}
