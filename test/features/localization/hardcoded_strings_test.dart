import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _baselinePath =
    'test/features/localization/hardcoded_strings_baseline.json';

void main() {
  test('hardcoded user-visible strings match the shrinking baseline', () {
    final data = jsonDecode(
      File(_baselinePath).readAsStringSync(),
    ) as Map<String, Object?>;
    final baseline = data.map(
      (path, counts) => MapEntry(path, Map<String, int>.from(counts as Map)),
    );
    final actual = _scanSources();
    final changes = <String>[];
    final paths = {...baseline.keys, ...actual.keys}.toList()..sort();
    for (final path in paths) {
      final before = baseline[path] ?? const {};
      final after = actual[path] ?? const {};
      final texts = {...before.keys, ...after.keys}.toList()..sort();
      for (final text in texts) {
        final allowed = before[text] ?? 0;
        final found = after[text] ?? 0;
        if (found > allowed) {
          changes.add(
            '$path: new hardcoded copy ${jsonEncode(text)} ($found, allowed $allowed)',
          );
        }
        if (found < allowed) {
          changes.add(
            '$path: remove stale baseline copy ${jsonEncode(text)} ($allowed → $found)',
          );
        }
      }
    }
    expect(changes, isEmpty, reason: changes.join('\n'));
  });

  test(
    'copy scan handles indirect UI copy and ignores source-only literals',
    () {
      const source = r'''
import 'package:flutter/material.dart';
// Text('comment')
const captions = {'internal': 'Indirect copy'};
AssetImage('assets/logo.png');
Text(ok ? 'All good' : "Try again", key: ValueKey('status'));
Text('First ' 'second');
Semantics(label: 'AurenMax');
''';
      expect(_scanFile('lib/example/presentation/example.dart', source), {
        'Indirect copy': 1,
        'All good': 1,
        'Try again': 1,
        'First second': 1,
      });
      expect(_scanFile('lib/example.dart', "Text('Direct copy');"), {
        'Direct copy': 1,
      });
    },
  );
}

const _stringPart =
    r"""r?'''(?:\\[\s\S]|(?!''')[\s\S])*'''|"""
    r'''r?"""(?:\\[\s\S]|(?!""")[\s\S])*"""|'''
    r"""r?'(?:\\.|[^'\\\r\n])*'|"""
    r'''r?"(?:\\.|[^"\\\r\n])*"''';
const _literal = '(?:$_stringPart)';
const _literalRun = '$_literal(?:\\s*$_literal)*';
final _stringParts = RegExp(_stringPart);
final _sourceStrings = RegExp(
  r'//[^\r\n]*|/\*[\s\S]*?\*/'
  r'|^[ \t]*(?:import|export|part)\s+[^;]*;'
  r'|\b(?:ValueKey|AssetImage|RegExp)(?:<[^>\n]+>)?\s*\(\s*'
  '$_literalRun'
  r'\s*\)'
  '|(?<copy>$_literalRun)',
  multiLine: true,
);
final _displayArgument = RegExp(
  r'\b(?:Text|SelectableText)\s*\(\s*$'
  r'|\b(?:tooltip|hintText|labelText|helperText|errorText|counterText|'
  r'semanticLabel|semanticsLabel|channelDescription)\s*:\s*$'
  r'|\b(?:TextSpan|Tooltip|Semantics)\s*\(\s*'
  r'(?:text|message|label|hint)\s*:\s*$',
);
final _routerPath = RegExp(
  r'(?:\bpath\s*:|\b(?:go|push)\s*\(|\b\w+Path\s*=)\s*$',
);
final _mapKeyPrefix = RegExp(r'[{,]\s*$');
final _mapKeySuffix = RegExp(r'\s*:');
final _switchPatternSuffix = RegExp(r'\s*=>');

// These declarations supply text to UI or Android from outside presentation.
final _copyDeclarations = {
  'lib/features/coach/domain/coach_rules.dart': RegExp(
    r'\bcrisisReply\s*=\s*$',
  ),
  'lib/features/gamification/domain/achievement_rules.dart': RegExp(
    r'\bAchievementDef\(\s*(?:'
    '$_literalRun'
    r'\s*,\s*){1,2}$',
  ),
  'lib/features/reminders/data/local_notifications_scheduler.dart': RegExp(
    r'\bAndroidNotificationDetails\(\s*'
    '$_literalRun'
    r'\s*,\s*$',
  ),
  'lib/features/reminders/domain/reminder_models.dart': RegExp(
    r'\b(?:title|body)\s*:\s*$',
  ),
  'lib/features/today/domain/plan_templates.dart': RegExp(
    r'\b(?:title|why)\s*:\s*$',
  ),
};

Map<String, Map<String, int>> _scanSources() {
  final results = <String, Map<String, int>>{};
  for (final file in Directory(
    'lib',
  ).listSync(recursive: true).whereType<File>()) {
    final path = file.path.replaceAll(Platform.pathSeparator, '/');
    if (!path.endsWith('.dart') ||
        path.endsWith('.g.dart') ||
        path.startsWith('lib/l10n/app_localizations')) {
      continue;
    }
    final copies = _scanFile(path, file.readAsStringSync());
    if (copies.isNotEmpty) results[path] = copies;
  }
  return results;
}

Map<String, int> _scanFile(String path, String source) {
  final presentation =
      path.contains('/presentation/') ||
      (path.startsWith('lib/app/') && !path.startsWith('lib/app/theme/'));
  final declaration = _copyDeclarations[path];
  final copies = <String, int>{};
  for (final match in _sourceStrings.allMatches(source)) {
    final literal = match.namedGroup('copy');
    if (literal == null) continue;
    final prefix = source.substring(0, match.start);
    final visible =
        presentation ||
        _displayArgument.hasMatch(prefix) ||
        (declaration?.hasMatch(prefix) ?? false);
    if (!visible) continue;
    if (_switchPatternSuffix.matchAsPrefix(source, match.end) != null) continue;
    if (_mapKeyPrefix.hasMatch(prefix) &&
        _mapKeySuffix.matchAsPrefix(source, match.end) != null) {
      continue;
    }
    final text = _stringParts
        .allMatches(literal)
        .map((part) => _withoutQuotes(part[0]!))
        .join();
    if (text.trim().isEmpty ||
        text == 'AurenMax' ||
        (path == 'lib/app/router.dart' &&
            (text.startsWith('/') || _routerPath.hasMatch(prefix)))) {
      continue;
    }
    copies.update(text, (count) => count + 1, ifAbsent: () => 1);
  }
  return copies;
}

String _withoutQuotes(String literal) {
  final start = literal.startsWith('r') ? 1 : 0;
  final quote = literal[start];
  final size = literal.startsWith(quote * 3, start) ? 3 : 1;
  return literal.substring(start + size, literal.length - size);
}
