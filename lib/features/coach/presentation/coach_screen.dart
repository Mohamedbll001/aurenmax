import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Bidi;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../ai/application/ai_providers.dart';
import '../../ai/domain/ai_provider.dart';
import '../../wellbeing/application/wellbeing_routes.dart';
import '../application/coach_controller.dart';
import '../domain/coach_rules.dart';

String _failureText(AppLocalizations l10n, AiFailure f) => switch (f) {
  AiFailure.unavailable => l10n.coachUnavailable,
  AiFailure.modelMissing => l10n.coachModelMissing,
  AiFailure.timeout => l10n.coachTimeout,
  AiFailure.badResponse => l10n.coachBadResponse,
};

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send([String? suggestion]) {
    final state = ref.read(coachControllerProvider);
    if (state.replying || state.clearing) return;
    final text = suggestion ?? _input.text;
    if (text.trim().isEmpty) return;
    if (suggestion == null) _input.clear();
    ref.read(coachControllerProvider.notifier).send(text);
  }

  Future<void> _confirmClear() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.deleteChatTitle),
        content: Text(l10n.deleteChatBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await ref.read(coachControllerProvider.notifier).clear();
    }
  }

  Widget _empty(AppLocalizations l10n, bool available) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(l10n.yourCoach, style: AppTypography.h2),
          const SizedBox(height: 8),
          Text(
            available ? l10n.coachTopics : l10n.coachNotEnabled,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
          if (available) ...[
            const SizedBox(height: 16),
            for (final s in [
              l10n.coachSleepPrompt,
              l10n.coachWaterPrompt,
              l10n.coachMorningPrompt,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () => _send(s),
                  child: Text(s),
                ),
              ),
          ],
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(coachControllerProvider);
    final controller = ref.read(coachControllerProvider.notifier);
    final messages =
        ref.watch(chatMessagesProvider).valueOrNull ?? const <ChatMessage>[];
    final available = ref.watch(aiProvider) is! UnavailableAiProvider;
    final failure = state.failure;
    final unanswered =
        !state.replying &&
        !state.clearing &&
        messages.isNotEmpty &&
        messages.last.role == AiRole.user.name;

    final bubbles = [
      for (final m in messages)
        _Bubble(text: m.content, mine: m.role == AiRole.user.name),
      if (state.replying)
        _Bubble(
          text: state.partial.isEmpty ? l10n.thinking : state.partial,
          mine: false,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.coach),
        actions: [
          if (messages.isNotEmpty && !state.clearing)
            IconButton(
              key: const ValueKey('coach-clear'),
              tooltip: l10n.deleteChat,
              onPressed: _confirmClear,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: bubbles.isEmpty
                  ? _empty(l10n, available)
                  : ListView(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      children: bubbles.reversed.toList(),
                    ),
            ),
            if (failure != null || unanswered)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        failure == null
                            ? l10n.noReply
                            : _failureText(l10n, failure),
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('coach-retry'),
                      onPressed: available ? controller.retry : null,
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.coachDisclaimer, style: AppTypography.labelSmall),
                TextButton(
                  onPressed: () => context.push(wellbeingPath),
                  child: Text(l10n.wellbeingResources),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('coach-input'),
                      controller: _input,
                      enabled: available && !state.clearing,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(coachMaxInputChars),
                      ],
                      decoration: InputDecoration(
                        hintText: l10n.coachMessage,
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (state.replying)
                    IconButton.filled(
                      key: const ValueKey('coach-stop'),
                      tooltip: l10n.stop,
                      onPressed: controller.stop,
                      icon: const Icon(Icons.stop),
                    )
                  else
                    IconButton.filled(
                      key: const ValueKey('coach-send'),
                      tooltip: l10n.send,
                      onPressed: available && !state.clearing ? _send : null,
                      icon: const Icon(Icons.arrow_upward),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool mine;

  const _Bubble({required this.text, required this.mine});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: mine ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          textDirection: Bidi.detectRtlDirectionality(text)
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: AppTypography.bodyLarge.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
