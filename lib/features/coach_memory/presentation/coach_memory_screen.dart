import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/ui/app_components.dart';
import '../../../core/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../application/memory_providers.dart';
import 'memory_editor.dart';

enum _MemoryAction { edit, delete }

class CoachMemoryScreen extends ConsumerWidget {
  const CoachMemoryScreen({super.key});

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(CoachMemoryActions) action,
  ) async {
    try {
      await action(await ref.read(coachMemoryActionsProvider.future));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).memoryFailure)),
        );
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, int? id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          id == null ? l10n.memoryDeleteAllQuestion : l10n.memoryDeleteQuestion,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _change(
      context,
      ref,
      (actions) => id == null ? actions.deleteAll() : actions.delete(id),
    );
  }

  void _edit(BuildContext context, [CoachMemory? memory]) {
    showDialog<void>(
      context: context,
      builder: (_) => MemoryEditor(memory: memory),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final memories = ref.watch(coachMemoriesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.coachMemory)),
      body: SafeArea(
        top: false,
        child: AppBackdrop(
          child: memories.when(
            loading: () => ListView(
              padding: const EdgeInsets.all(20),
              children: [AppStatePanel(title: l10n.coachMemory, loading: true)],
            ),
            error: (_, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppStatePanel(
                  title: l10n.memoryLoadFailed,
                  icon: Icons.lock_outline_rounded,
                ),
              ],
            ),
            data: (items) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  l10n.memoryIntro,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.memoryShareNote,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.memoryAdd),
                ),
                if (items.isEmpty) ...[
                  const SizedBox(height: 16),
                  AppStatePanel(
                    title: l10n.memoryEmpty,
                    icon: Icons.bookmark_border_rounded,
                  ),
                ],
                for (final memory in items)
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(memory.content),
                          subtitle: Text(
                            memoryCategoryName(l10n, memory.category),
                          ),
                          trailing: PopupMenuButton<_MemoryAction>(
                            onSelected: (choice) => switch (choice) {
                              _MemoryAction.edit => _edit(context, memory),
                              _MemoryAction.delete => _delete(
                                context,
                                ref,
                                memory.id,
                              ),
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: _MemoryAction.edit,
                                child: Text(l10n.memoryEdit),
                              ),
                              PopupMenuItem(
                                value: _MemoryAction.delete,
                                child: Text(l10n.memoryDelete),
                              ),
                            ],
                          ),
                        ),
                        SwitchListTile(
                          title: Text(l10n.memoryUse),
                          subtitle: Text(
                            memory.enabled
                                ? l10n.memoryEnabled
                                : l10n.memoryDisabled,
                          ),
                          value: memory.enabled,
                          onChanged: (enabled) => _change(
                            context,
                            ref,
                            (actions) => actions.setEnabled(memory.id, enabled),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (items.isNotEmpty)
                  TextButton(
                    onPressed: () => _delete(context, ref, null),
                    child: Text(l10n.memoryDeleteAll),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
