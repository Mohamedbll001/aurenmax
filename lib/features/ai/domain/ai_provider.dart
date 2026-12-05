/// Pure Dart: what the app needs from any language model.
library;

enum AiRole { system, user, assistant }

class AiMessage {
  final AiRole role;
  final String content;

  const AiMessage(this.role, this.content);
}

enum AiFailure { unavailable, modelMissing, timeout, badResponse }

class AiException implements Exception {
  final AiFailure failure;

  /// Diagnostic context for the provider. Presentation uses [failure].
  final String detail;

  const AiException(this.failure, this.detail);

  @override
  String toString() => 'AiException(${failure.name})';
}

abstract class AiProvider {
  String get name;

  /// Streams the reply in pieces. Errors arrive as [AiException].
  Stream<String> chat(
    List<AiMessage> messages, {
    Map<String, Object>? jsonSchema,
  });
}

/// Used when no model can be reached in this build.
class UnavailableAiProvider implements AiProvider {
  final String reason;

  const UnavailableAiProvider(this.reason);

  @override
  String get name => 'Unavailable';

  @override
  Stream<String> chat(
    List<AiMessage> messages, {
    Map<String, Object>? jsonSchema,
  }) => Stream.error(AiException(AiFailure.unavailable, reason));
}
