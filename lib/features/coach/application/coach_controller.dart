import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/chat_dao.dart';
import '../../../core/database/database_providers.dart';
import '../../ai/application/ai_providers.dart';
import '../../ai/domain/ai_provider.dart';
import '../../localization/application/language_providers.dart';
import '../../onboarding/application/onboarding_controller.dart'
    show clockProvider;
import '../domain/coach_rules.dart';

final chatMessagesProvider = StreamProvider<List<ChatMessage>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.chatDao.watchAll();
});

class CoachState {
  final bool replying;

  /// The reply received so far.
  final String partial;
  final AiFailure? failure;

  const CoachState({this.replying = false, this.partial = '', this.failure});
}

final coachControllerProvider = NotifierProvider<CoachController, CoachState>(
  CoachController.new,
);

class CoachController extends Notifier<CoachState> {
  StreamSubscription<String>? _sub;
  StringBuffer? _pending;

  /// Changes on every new action, so older async work knows it must stop.
  int _turn = 0;

  @override
  CoachState build() {
    ref.onDispose(_cancel);
    return const CoachState();
  }

  Future<void> send(String text) async {
    final clean = limitInput(text);
    if (state.replying || clean.isEmpty) return;
    final turn = ++_turn;
    state = const CoachState(replying: true);
    final dao = await _dao();
    await _save(dao, AiRole.user, clean);
    await _reply(turn, dao);
  }

  /// Answers the last user message again.
  Future<void> retry() async {
    if (state.replying) return;
    final turn = ++_turn;
    state = const CoachState(replying: true);
    await _reply(turn, await _dao());
  }

  /// Stops the reply and keeps what already arrived.
  Future<void> stop() async {
    if (!state.replying) return;
    _turn++;
    _cancel();
    final partial = _take();
    if (partial.isNotEmpty) {
      await _save(await _dao(), AiRole.assistant, partial);
    }
    state = const CoachState();
  }

  Future<void> clear() async {
    _turn++;
    _cancel();
    _pending = null;
    await (await _dao()).clear();
    state = const CoachState();
  }

  Future<void> _reply(int turn, ChatDao dao) async {
    final history = await dao.latest(coachHistoryLimit);
    if (turn != _turn) return;
    if (history.isEmpty || history.last.role != AiRole.user.name) {
      state = const CoachState();
      return;
    }
    if (needsCrisisReply(history.last.content)) {
      await _save(
        dao,
        AiRole.assistant,
        ref.read(appMessagesProvider).crisisReply,
      );
      if (turn == _turn) state = const CoachState();
      return;
    }

    final buffer = _pending = StringBuffer();
    final messages = buildCoachPrompt([
      for (final m in history)
        AiMessage(AiRole.values.byName(m.role), m.content),
    ]);
    _sub = ref
        .read(aiProvider)
        .chat(messages)
        .listen(
          (piece) {
            buffer.write(piece);
            state = CoachState(replying: true, partial: buffer.toString());
          },
          onError: (Object e) {
            debugPrint('AurenMax coach: $e');
            _pending = null;
            state = CoachState(
              failure: e is AiException ? e.failure : AiFailure.badResponse,
            );
          },
          onDone: () => unawaited(_finish(turn, dao)),
          cancelOnError: true,
        );
  }

  Future<void> _finish(int turn, ChatDao dao) async {
    if (turn != _turn) return;
    final reply = _take();
    if (reply.isEmpty) {
      state = const CoachState(failure: AiFailure.badResponse);
      return;
    }
    await _save(dao, AiRole.assistant, reply);
    if (turn == _turn) state = const CoachState();
  }

  String _take() {
    final text = _pending?.toString().trim() ?? '';
    _pending = null;
    return text;
  }

  void _cancel() {
    final sub = _sub;
    _sub = null;
    if (sub == null) return;
    // Not awaited: a stalled network read can delay cancel() for a long time.
    unawaited(sub.cancel().then((_) {}, onError: (Object _) {}));
  }

  Future<ChatDao> _dao() async =>
      (await ref.read(appDatabaseProvider.future)).chatDao;

  Future<void> _save(ChatDao dao, AiRole role, String content) =>
      dao.add(role: role.name, content: content, at: ref.read(clockProvider)());
}
