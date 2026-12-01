import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'chat_dao.g.dart';

@DriftAccessor(tables: [ChatMessages])
class ChatDao extends DatabaseAccessor<AppDatabase> with _$ChatDaoMixin {
  ChatDao(super.db);

  Stream<List<ChatMessage>> watchAll() =>
      (select(chatMessages)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  /// The newest [count] messages, oldest first.
  Future<List<ChatMessage>> latest(int count) async {
    final query = select(chatMessages)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(count);
    return (await query.get()).reversed.toList();
  }

  Future<int> add({
    required String role,
    required String content,
    required DateTime at,
  }) => into(chatMessages).insert(
    ChatMessagesCompanion.insert(role: role, content: content, createdAt: at),
  );

  Future<int> clear() => delete(chatMessages).go();
}
