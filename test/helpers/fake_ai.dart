import 'dart:async';

import 'package:aurenmax/features/ai/domain/ai_provider.dart';

/// The test decides what the model answers, through [reply].
class FakeAi implements AiProvider {
  final calls = <List<AiMessage>>[];
  final schemas = <Map<String, Object>?>[];
  StreamController<String> reply = StreamController<String>();

  @override
  String get name => 'Fake';

  @override
  Stream<String> chat(
    List<AiMessage> messages, {
    Map<String, Object>? jsonSchema,
  }) {
    calls.add(messages);
    schemas.add(jsonSchema);
    reply = StreamController<String>();
    return reply.stream;
  }
}
