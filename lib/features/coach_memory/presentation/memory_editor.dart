import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/memory_providers.dart';
import '../domain/memory_rules.dart';

String memoryCategoryName(AppLocalizations l10n, String category) =>
    switch (MemoryCategory.values.byName(category)) {
      MemoryCategory.goal => l10n.memoryGoal,
      MemoryCategory.routine => l10n.memoryRoutine,
      MemoryCategory.preference => l10n.memoryPreference,
    };

class MemoryEditor extends ConsumerStatefulWidget {
  const MemoryEditor({super.key, required this.memory});

  final CoachMemory? memory;

  @override
  ConsumerState<MemoryEditor> createState() => _MemoryEditorState();
}

class _MemoryEditorState extends ConsumerState<MemoryEditor> {
  late final _text = TextEditingController(text: widget.memory?.content);
  late var _category = widget.memory == null
      ? MemoryCategory.goal
      : MemoryCategory.values.byName(widget.memory!.category);
  late var _enabled = widget.memory?.enabled ?? false;
  bool _saving = false;
  MemoryWriteResult? _result;

  Future<void> _save() async {
    setState(() => _saving = true);
    MemoryWriteResult result;
    try {
      final actions = await ref.read(coachMemoryActionsProvider.future);
      result = await actions.save(
        id: widget.memory?.id,
        category: _category,
        text: _text.text,
        enabled: _enabled,
      );
    } catch (_) {
      result = MemoryWriteResult.missing;
    }
    if (!mounted) return;
    if (result == MemoryWriteResult.saved) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _result = result;
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = switch (_result) {
      MemoryWriteResult.blank => l10n.memoryBlank,
      MemoryWriteResult.tooLong => l10n.memoryTooLong(
        localizedNumber(l10n, maxMemoryCharacters),
      ),
      MemoryWriteResult.sensitive => l10n.memorySensitive,
      MemoryWriteResult.atLimit => l10n.memoryAtLimit(
        localizedNumber(l10n, maxCoachMemories),
      ),
      MemoryWriteResult.missing => l10n.memoryFailure,
      _ => null,
    };
    return AlertDialog(
      scrollable: true,
      title: Text(widget.memory == null ? l10n.memoryAdd : l10n.memoryEdit),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<MemoryCategory>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.memoryCategory),
            isExpanded: true,
            items: [
              for (final category in MemoryCategory.values)
                DropdownMenuItem(
                  value: category,
                  child: Text(memoryCategoryName(l10n, category.name)),
                ),
            ],
            onChanged: _saving
                ? null
                : (choice) {
                    if (choice != null) setState(() => _category = choice);
                  },
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            enabled: !_saving,
            maxLength: maxMemoryCharacters,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.memoryText,
              errorText: error,
              errorMaxLines: 4,
            ),
            onChanged: (_) => setState(() => _result = null),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.memoryUse),
            value: _enabled,
            onChanged: _saving
                ? null
                : (enabled) => setState(() => _enabled = enabled),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
      ],
    );
  }
}
