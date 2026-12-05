import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _locales = ['en', 'fr', 'ar', 'es'];

void main() {
  final bundles = {
    for (final locale in _locales)
      locale: jsonDecode(
        File('lib/l10n/app_$locale.arb').readAsStringSync(),
      ) as Map<String, Object?>,
  };
  final template = bundles['en']!;
  final keys = _messageKeys(template);
  final useEscaping = RegExp(
    r'^\s*use-escaping:\s*true\b',
    multiLine: true,
  ).hasMatch(File('l10n.yaml').readAsStringSync());

  test('all ARBs have the same nonempty message keys as English', () {
    expect(keys, isNotEmpty);
    for (final locale in _locales) {
      final bundle = bundles[locale]!;
      expect(bundle['@@locale'], locale, reason: 'app_$locale.arb');
      expect(_messageKeys(bundle), keys, reason: 'app_$locale.arb');
      for (final key in keys) {
        expect(
          bundle[key],
          isA<String>().having((s) => s.trim(), 'text', isNotEmpty),
          reason: 'app_$locale.arb:$key',
        );
      }
    }
  });

  test('ARB placeholder names and definitions agree with the template', () {
    for (final key in keys) {
      final expected = _definitions(template, key, 'app_en.arb:$key');
      for (final locale in _locales) {
        _expectPlaceholders(
          bundles[locale]!,
          key,
          locale,
          expected,
          useEscaping: useEscaping,
        );
      }
    }
  });

  test('placeholder check handles nested ICU messages and escaping', () {
    const message =
        '{count, plural, =0{None} other{'
        '{mode, select, short{{name}} other{{date, date, ::yMd}}}}} '
        "'{literal}'";
    expect(_IcuArguments(message, useEscaping: true).read(), {
      'count',
      'mode',
      'name',
      'date',
    });
    expect(_IcuArguments("L'utilisateur {name}").read(), {'name'});
  });

  test(
    'placeholder check rejects renamed arguments and conflicting metadata',
    () {
      const expected = {
        'count': {'type': 'int', 'format': 'decimalPattern'},
      };
      _expectPlaceholders({'tasks': '{count} tâches'}, 'tasks', 'fr', expected);
      expect(
        () => _expectPlaceholders(
          {'tasks': '{total} tâches'},
          'tasks',
          'fr',
          expected,
        ),
        throwsA(isA<TestFailure>()),
      );
      expect(
        () => _expectPlaceholders(
          {
            'tasks': '{count} tâches',
            '@tasks': {
              'placeholders': {
                'count': {'type': 'String'},
              },
            },
          },
          'tasks',
          'fr',
          expected,
        ),
        throwsA(isA<TestFailure>()),
      );
    },
  );
}

Set<String> _messageKeys(Map<String, Object?> bundle) => {
  for (final key in bundle.keys)
    if (!key.startsWith('@')) key,
};

Map<String, Map<String, Object?>> _definitions(
  Map<String, Object?> bundle,
  String key,
  String location,
) {
  final metadata = bundle['@$key'];
  if (metadata == null) return {};
  expect(metadata, isA<Map<String, Object?>>(), reason: location);
  final placeholders = (metadata as Map<String, Object?>)['placeholders'];
  if (placeholders == null) return {};
  expect(placeholders, isA<Map<String, Object?>>(), reason: location);
  return (placeholders as Map<String, Object?>).map((name, value) {
    final reason = '$location placeholder $name';
    expect(value, isA<Map<String, Object?>>(), reason: reason);
    final definition = value as Map<String, Object?>;
    for (final field in ['type', 'format', 'example']) {
      if (definition.containsKey(field)) {
        expect(
          definition[field],
          isA<String>().having((s) => s.trim(), field, isNotEmpty),
          reason: reason,
        );
      }
    }
    if (definition.containsKey('optionalParameters')) {
      expect(
        definition['optionalParameters'],
        isA<Map<String, Object?>>(),
        reason: reason,
      );
    }
    final customDateFormat = definition['isCustomDateFormat'];
    if (customDateFormat != null) {
      expect(
        customDateFormat,
        anyOf(isA<bool>(), 'true', 'false'),
        reason: reason,
      );
    }
    return MapEntry(name, {
      for (final entry in definition.entries)
        if (entry.key != 'description' &&
            entry.key != 'example' &&
            entry.key != 'isCustomDateFormat')
          entry.key: entry.value,
      if (customDateFormat != null)
        'isCustomDateFormat':
            customDateFormat == true || customDateFormat == 'true',
    });
  });
}

void _expectPlaceholders(
  Map<String, Object?> bundle,
  String key,
  String locale,
  Map<String, Map<String, Object?>> expected, {
  bool useEscaping = false,
}) {
  final location = 'app_$locale.arb:$key';
  final value = bundle[key];
  expect(value, isA<String>(), reason: location);
  final Set<String> arguments;
  try {
    arguments = _IcuArguments(value as String, useEscaping: useEscaping).read();
  } on FormatException catch (error) {
    fail('$location: ${error.message}');
  }
  expect(arguments, expected.keys.toSet(), reason: '$location ICU arguments');

  // Flutter inherits each omitted translation definition from the template.
  final definitions = _definitions(bundle, key, location);
  for (final entry in definitions.entries) {
    expect(entry.value, expected[entry.key], reason: '$location @${entry.key}');
  }
}

/// Reads argument names without mistaking a plural/select branch body for an
/// argument. Flutter gen-l10n performs the full ICU syntax validation.
class _IcuArguments {
  _IcuArguments(String message, {bool useEscaping = false})
    : _message = useEscaping
          ? message.replaceAll(RegExp(r"'[^']*'"), '')
          : message;

  static final _header = RegExp(
    r'\{\s*([A-Za-z_]\w*)\s*(?:\}|,\s*(plural|select|date|time)\s*,)',
  );
  static final _branch = RegExp(r'\s*(?:=\d+|\w+)\s*\{');
  static final _skeleton = RegExp(r'\s*::\s*\w+\s*\}');
  static final _closingBrace = RegExp(r'\s*\}');

  final String _message;
  final _names = <String>{};
  var _offset = 0;

  Set<String> read() {
    _readMessage(nested: false);
    return _names;
  }

  void _readMessage({required bool nested}) {
    while (_offset < _message.length) {
      switch (_message[_offset++]) {
        case '{':
          _offset--;
          _readArgument();
        case '}':
          if (!nested) throw const FormatException('Unexpected closing brace');
          return;
      }
    }
    if (nested) throw const FormatException('Unclosed ICU branch');
  }

  void _readArgument() {
    final header = _consume(_header);
    if (header == null) throw const FormatException('Invalid ICU argument');
    _names.add(header[1]!);
    switch (header[2]) {
      case 'select' || 'plural':
        while (_consume(_branch) != null) {
          _readMessage(nested: true);
        }
        if (_consume(_closingBrace) == null) {
          throw const FormatException('Unclosed ICU select or plural');
        }
      case 'date' || 'time':
        if (_consume(_skeleton) == null) {
          throw const FormatException('Invalid ICU date or time skeleton');
        }
    }
  }

  Match? _consume(RegExp pattern) {
    final match = pattern.matchAsPrefix(_message, _offset);
    if (match != null) _offset = match.end;
    return match;
  }
}
