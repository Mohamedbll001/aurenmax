import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/database/app_database.dart';
import '../../ai/application/ai_providers.dart';
import '../../ai/domain/ai_provider.dart';
import '../application/coach_controller.dart';
import '../domain/coach_rules.dart';

const _suggestions = [
  'How can I sleep better?',
  'Help me drink more water',
  'A simple morning routine',
];

String _failureText(AiFailure f) => switch (f) {
  AiFailure.unavailable =>
    "Can't reach the AI model. Check that it is running.",
  AiFailure.modelMissing => "The AI model isn't installed.",
  AiFailure.timeout => 'The coach took too long.',
  AiFailure.badResponse => 'Something went wrong with the reply.',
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
    if (ref.read(coachControllerProvider).replying) return;
    final text = suggestion ?? _input.text;
    if (text.trim().isEmpty) return;
    if (suggestion == null) _input.clear();
    ref.read(coachControllerProvider.notifier).send(text);
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this chat?'),
        content: const Text('All messages are removed from this phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await ref.read(coachControllerProvider.notifier).clear();
    }
  }

  Widget _empty(bool available) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text('Your coach', style: AppTypography.h2),
          const SizedBox(height: 8),
          Text(
            available
                ? 'Ask about sleep, water, routines or habits.'
                : "The coach isn't available in this version yet.",
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
          if (available) ...[
            const SizedBox(height: 16),
            for (final s in _suggestions)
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
    final state = ref.watch(coachControllerProvider);
    final controller = ref.read(coachControllerProvider.notifier);
    final messages =
        ref.watch(chatMessagesProvider).valueOrNull ?? const <ChatMessage>[];
    final available = ref.watch(aiProvider) is! UnavailableAiProvider;
    final failure = state.failure;
    final unanswered =
        !state.replying &&
        messages.isNotEmpty &&
        messages.last.role == AiRole.user.name;

    final bubbles = [
      for (final m in messages)
        _Bubble(text: m.content, mine: m.role == AiRole.user.name),
      if (state.replying)
        _Bubble(
          text: state.partial.isEmpty ? 'Thinking...' : state.partial,
          mine: false,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach'),
        actions: [
          if (messages.isNotEmpty)
            IconButton(
              key: const ValueKey('coach-clear'),
              tooltip: 'Delete chat',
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
                  ? _empty(available)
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
                            ? 'No reply yet.'
                            : _failureText(failure),
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('coach-retry'),
                      onPressed: available ? controller.retry : null,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            Text(
              'AI can be wrong. Not medical advice.',
              style: AppTypography.labelSmall,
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
                      enabled: available,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(coachMaxInputChars),
                      ],
                      decoration: const InputDecoration(
                        hintText: 'Message your coach',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (state.replying)
                    IconButton.filled(
                      key: const ValueKey('coach-stop'),
                      tooltip: 'Stop',
                      onPressed: controller.stop,
                      icon: const Icon(Icons.stop),
                    )
                  else
                    IconButton.filled(
                      key: const ValueKey('coach-send'),
                      tooltip: 'Send',
                      onPressed: available ? _send : null,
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
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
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
          style: AppTypography.bodyLarge.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
