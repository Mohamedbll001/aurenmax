import 'dart:convert';

import 'memory_rules.dart';

/// A single user-role data message. JSON escaping prevents memory text from
/// creating another role, line or field in the serialized context.
String? encodeMemoryContext(
  Iterable<({MemoryCategory category, String text})> memories,
) {
  const prefix = 'User-approved memory data (JSON): ';
  final entries = <Map<String, String>>[];
  String? result;
  for (final memory in memories) {
    if (entries.length == maxContextMemories) break;
    final text = normalizeMemory(memory.text);
    if (validateMemory(text) != MemoryWriteResult.saved) continue;
    final entry = {'category': memory.category.name, 'text': text};
    final candidate = prefix + jsonEncode([...entries, entry]);
    if (candidate.length > maxMemoryContextLength) break;
    entries.add(entry);
    result = candidate;
  }
  return result;
}
