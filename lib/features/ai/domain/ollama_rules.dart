/// Emulator host loopback or a USB adb reverse connection.
bool isLocalHost(String host) =>
    const {'localhost', '127.0.0.1', '::1', '10.0.2.2'}.contains(host);

/// Ollama cloud tags run on remote servers.
bool isCloudModel(String model) {
  final tag = model.trim().toLowerCase().split(':').last;
  return tag == 'cloud' || tag.endsWith('-cloud');
}

/// Null means the development configuration is allowed.
String? ollamaConfigProblem(Uri url, String model) {
  if (url.scheme != 'http' && url.scheme != 'https') {
    return 'The Ollama URL must start with http or https.';
  }
  if (!isLocalHost(url.host)) {
    return 'Ollama must use a development loopback address.';
  }
  if (url.userInfo.isNotEmpty ||
      url.hasQuery ||
      url.hasFragment ||
      (url.path.isNotEmpty && url.path != '/')) {
    return 'Use an Ollama origin without credentials, path, query or fragment.';
  }
  if (model.trim().isEmpty) return 'No model name.';
  if (isCloudModel(model)) return 'Cloud models are not allowed.';
  return null;
}
