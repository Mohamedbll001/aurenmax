import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/chat_dao.dart';
import '../../../core/database/database_providers.dart';
import '../../ai/application/ai_providers.dart';
import '../../ai/domain/ai_provider.dart';
import '../../coach_memory/application/memory_providers.dart';
import '../../localization/application/language_providers.dart';
import '../../onboarding/application/onboarding_controller.dart'
    show clockProvider;
import '../../wellbeing/domain/wellbeing_rules.dart';
import '../domain/coach_rules.dart';
import '../domain/coach_safety.dart';
import '../domain/darija_reply.dart';

// One local bit for this chat, cleared with the chat. Never sent to a model.
const _chatAdultOnlySetting = 'coach_chat_adult_only';

final chatMessagesProvider = StreamProvider<List<ChatMessage>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.chatDao.watchAll();
});

class CoachState {
  final bool replying;
  final bool clearing;

  /// The reply received so far.
  final String partial;
  final AiFailure? failure;

  const CoachState({
    this.replying = false,
    this.clearing = false,
    this.partial = '',
    this.failure,
  });
}

final coachControllerProvider = NotifierProvider<CoachController, CoachState>(
  CoachController.new,
);

class CoachController extends Notifier<CoachState> {
  StreamSubscription<String>? _sub;
  StringBuffer? _pending;
  Timer? _replyDeadline;

  /// Changes on every new action, so older async work knows it must stop.
  int _turn = 0;

  @override
  CoachState build() {
    ref.onDispose(() {
      _turn++;
      _pending = null;
      _cancel();
    });
    return const CoachState();
  }

  Future<void> send(String text) async {
    final clean = limitInput(text);
    if (state.replying || state.clearing || clean.isEmpty) return;
    final turn = ++_turn;
    state = const CoachState(replying: true);
    try {
      final dao = await _dao();
      if (turn != _turn) return;
      await _save(dao, AiRole.user, clean);
      await _reply(turn, dao);
    } catch (_) {
      _fail(turn, AiFailure.badResponse);
    }
  }

  /// Answers the last user message again.
  Future<void> retry() async {
    if (state.replying || state.clearing) return;
    final turn = ++_turn;
    state = const CoachState(replying: true);
    try {
      await _reply(turn, await _dao());
    } catch (_) {
      _fail(turn, AiFailure.badResponse);
    }
  }

  /// Stops the reply and keeps what already arrived.
  Future<void> stop() async {
    if (!state.replying) return;
    final partial = _pending == null ? '' : state.partial.trim();
    final turn = ++_turn;
    _pending = null;
    _cancel();
    try {
      if (partial.isNotEmpty) {
        final dao = await _dao();
        if (turn != _turn) return;
        await _save(dao, AiRole.assistant, partial);
      }
      if (turn == _turn) state = const CoachState();
    } catch (_) {
      _fail(turn, AiFailure.badResponse);
    }
  }

  Future<void> clear() async {
    if (state.clearing) return;
    final turn = ++_turn;
    _cancel();
    _pending = null;
    state = const CoachState(clearing: true);
    try {
      final db = await ref.read(appDatabaseProvider.future);
      if (turn != _turn) return;
      await db.transaction(() async {
        await db.chatDao.clear();
        await db.settingsDao.deleteValue(_chatAdultOnlySetting);
        await db.wellbeingDao.deleteCoachSignals();
      });
      if (turn == _turn) state = const CoachState();
    } catch (_) {
      _fail(turn, AiFailure.badResponse);
    }
  }

  Future<void> _reply(int turn, ChatDao dao) async {
    final history = await dao.latest(coachHistoryLimit);
    if (turn != _turn) return;
    if (history.isEmpty || history.last.role != AiRole.user.name) {
      state = const CoachState();
      return;
    }
    final l10n = ref.read(appMessagesProvider);
    final latest = history.last.content;
    final currentConcern = coachConcern(latest);
    var concern = currentConcern;
    try {
      final adultOnly = await _chatRestricted(turn, history);
      if (adultOnly && currentConcern != CoachConcern.crisis) {
        concern = CoachConcern.minor;
      }
    } catch (_) {
      // A recognized safety concern can still get a local reply. If the
      // restriction cannot be checked, an ordinary prompt must not proceed.
      if (concern == null) rethrow;
    }
    if (turn != _turn) return;
    if (concern != null) {
      await _recordWellbeingFlag(turn, concern);
      final text = switch (concern) {
        CoachConcern.crisis => l10n.crisisReply,
        CoachConcern.distress => l10n.coachDistress,
        CoachConcern.minor => l10n.coachAdultOnly,
        CoachConcern.restriction => l10n.coachRestrictive,
        CoachConcern.appearance => l10n.coachAppearance,
        CoachConcern.rating => l10n.coachRanking,
        CoachConcern.medical => l10n.coachMedical,
      };
      await _saveReply(turn, dao, text);
      return;
    }

    final historyMessages = [
      for (final m in history)
        if (m.role == AiRole.user.name || m.role == AiRole.assistant.name)
          AiMessage(AiRole.values.byName(m.role), m.content),
    ];
    final conversation = safeCoachHistory(historyMessages);
    final previous = conversation.reversed
        .where((message) => message.role == AiRole.assistant)
        .firstOrNull;
    final previousKey = coachReplyFingerprint(previous?.content ?? '');
    final previousAdvice = previousKey.split(' ').length >= 5
        ? previousKey
        : null;
    final darija = looksLikeRomanizedDarija(latest);
    if (darija && history.length == 1) {
      final directReply = directRomanizedDarijaReply(latest);
      if (directReply != null) {
        await _saveReply(turn, dao, directReply);
        return;
      }
    }
    if (darija &&
        !hasRomanizedDarijaIntent(latest, hasConversation: previous != null)) {
      await _saveReply(turn, dao, l10n.coachDarijaUnclear);
      return;
    }

    final ai = ref.read(aiProvider);
    final memoryContext = ai is UnavailableAiProvider
        ? null
        : await loadCoachMemoryContext(
            await ref.read(appDatabaseProvider.future),
          );
    if (turn != _turn) return;

    final messages = buildCoachPrompt(
      conversation,
      memoryContext: memoryContext,
      romanizedDarija: darija,
    );
    final buffer = _pending = StringBuffer();
    _replyDeadline = Timer(ref.read(coachReplyTimeoutProvider), () {
      if (turn == _turn && identical(_pending, buffer)) {
        _fail(turn, AiFailure.timeout);
      }
    });
    _sub = ai
        .chat(messages, jsonSchema: darija ? romanizedDarijaSchema : null)
        .listen(
          (piece) {
            if (turn != _turn || !identical(_pending, buffer)) return;
            buffer.write(piece);
            final received = buffer.toString();
            if (buffer.length > 3000 ||
                (!darija && unsafeCoachOutput(received))) {
              _pending = null;
              _cancel();
              state = const CoachState(replying: true);
              unawaited(
                _saveReply(
                  turn,
                  dao,
                  darija ? l10n.coachDarijaUnclear : l10n.coachSafetyFallback,
                ),
              );
            } else if (!darija &&
                !(previousAdvice?.startsWith(coachReplyFingerprint(received)) ??
                    false)) {
              state = CoachState(replying: true, partial: received);
            }
          },
          onError: (Object e) {
            if (!identical(_pending, buffer)) return;
            final failure = e is AiException
                ? e.failure
                : AiFailure.badResponse;
            if (darija && failure == AiFailure.badResponse) {
              _pending = null;
              _cancel();
              unawaited(_saveReply(turn, dao, l10n.coachDarijaUnclear));
            } else {
              _fail(turn, failure);
            }
          },
          onDone: () {
            if (identical(_pending, buffer)) {
              unawaited(
                _finish(
                  turn,
                  dao,
                  darijaInput: darija ? latest : null,
                  previousAdvice: previousAdvice,
                ),
              );
            }
          },
          cancelOnError: true,
        );
  }

  Future<bool> _chatRestricted(int turn, List<ChatMessage> history) async {
    final db = await ref.read(appDatabaseProvider.future);
    if (turn != _turn) return false;
    final settings = db.settingsDao;
    if (await settings.getValue(_chatAdultOnlySetting) == 'true') return true;
    if (turn != _turn ||
        !history.any(
          (message) =>
              message.role == AiRole.user.name &&
              reportsUnderage(message.content),
        )) {
      return false;
    }
    await settings.setValue(_chatAdultOnlySetting, 'true');
    return true;
  }

  Future<void> _finish(
    int turn,
    ChatDao dao, {
    required String? darijaInput,
    required String? previousAdvice,
  }) async {
    if (turn != _turn) return;
    final raw = _pending?.toString().trim() ?? '';
    _pending = null;
    _cancel();
    if (darijaInput == null && raw.isEmpty) {
      state = const CoachState(failure: AiFailure.badResponse);
      return;
    }

    final l10n = ref.read(appMessagesProvider);
    final reply = darijaInput == null
        ? raw
        : readRomanizedDarijaReply(raw, input: darijaInput);
    final answer = switch (reply) {
      null => l10n.coachDarijaUnclear,
      final text when unsafeCoachOutput(text) => l10n.coachSafetyFallback,
      final text when coachReplyFingerprint(text) == previousAdvice =>
        l10n.coachNextStepQuestion,
      final text => text,
    };
    await _saveReply(turn, dao, answer);
  }

  /// Records one local, unresolved signal per concern. Repeated messages do
  /// not create duplicates. A storage failure never blocks the safety reply.
  Future<void> _recordWellbeingFlag(int turn, CoachConcern concern) async {
    final flag = switch (concern) {
      CoachConcern.crisis => (kind: WellbeingFlagKind.distress, severity: 3),
      CoachConcern.distress => (kind: WellbeingFlagKind.distress, severity: 2),
      CoachConcern.appearance => (
        kind: WellbeingFlagKind.distress,
        severity: 1,
      ),
      CoachConcern.restriction => (
        kind: WellbeingFlagKind.restrictiveLanguage,
        severity: 2,
      ),
      _ => null,
    };
    if (flag == null) return;
    try {
      final db = await ref.read(appDatabaseProvider.future);
      if (turn != _turn) return;
      await db.wellbeingDao.ensureOpen(
        kind: flag.kind.storageKey,
        severity: flag.severity,
        at: ref.read(clockProvider)(),
      );
    } catch (_) {
      // Local wellbeing storage is best-effort; the reply still goes out.
    }
  }

  Future<void> _saveReply(int turn, ChatDao dao, String reply) async {
    if (turn != _turn) return;
    try {
      await _save(dao, AiRole.assistant, reply);
      if (turn == _turn) state = const CoachState();
    } catch (_) {
      _fail(turn, AiFailure.badResponse);
    }
  }

  void _fail(int turn, AiFailure failure) {
    if (turn != _turn) return;
    _pending = null;
    _cancel();
    state = CoachState(failure: failure);
  }

  void _cancel() {
    _replyDeadline?.cancel();
    _replyDeadline = null;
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
