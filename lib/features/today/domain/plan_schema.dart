import 'dart:convert';

import 'plan_generator.dart';
import 'plan_templates.dart';

Set<String> allowedPlanKeys(List<String> effectiveGoals) => {
  waterTemplate.key,
  for (final goal in effectiveGoals)
    for (final template in planTemplatesByGoal[goal]!) template.key,
};

Map<String, Object> planSchema(Set<String> allowed) => {
  'type': 'object',
  'additionalProperties': false,
  'required': ['taskKeys'],
  'properties': {
    'taskKeys': {
      'type': 'array',
      'minItems': minPlanSize,
      'maxItems': maxPlanSize,
      'uniqueItems': true,
      'items': {'type': 'string', 'enum': allowed.toList()},
    },
  },
};

/// Enforces the wire contract and the same local catalog used by XP and UI.
List<String>? decodePlan(String response, Set<String> allowed) {
  final Object? payload;
  try {
    payload = jsonDecode(response);
  } on FormatException {
    return null;
  }
  if (payload is! Map<String, dynamic> || payload.length != 1) return null;
  final keys = payload['taskKeys'];
  if (keys is! List ||
      keys.length < minPlanSize ||
      keys.length > maxPlanSize ||
      keys.any((key) => key is! String || !allowed.contains(key)) ||
      keys.toSet().length != keys.length ||
      !keys.contains(waterTemplate.key)) {
    return null;
  }
  return [
    waterTemplate.key,
    ...keys.cast<String>().where((key) => key != waterTemplate.key),
  ];
}
