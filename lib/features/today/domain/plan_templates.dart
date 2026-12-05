/// A task the daily plan can contain. `key` is stored in the database, so
/// never rename a key (add a new template instead).
class PlanTemplate {
  final String key;
  final String goal;

  const PlanTemplate({required this.key, required this.goal});
}

/// Always part of the plan.
const PlanTemplate waterTemplate = PlanTemplate(key: 'water', goal: 'general');

/// Keys must match OnboardingGoals.all. Each goal needs at least 2 templates.
const Map<String, List<PlanTemplate>> planTemplatesByGoal = {
  'skin': [
    PlanTemplate(key: 'skin_morning', goal: 'skin'),
    PlanTemplate(key: 'skin_evening', goal: 'skin'),
    PlanTemplate(key: 'skin_sunscreen', goal: 'skin'),
  ],
  'hair': [
    PlanTemplate(key: 'hair_scalp', goal: 'hair'),
    PlanTemplate(key: 'hair_style', goal: 'hair'),
  ],
  'grooming': [
    PlanTemplate(key: 'grooming_check', goal: 'grooming'),
    PlanTemplate(key: 'grooming_teeth', goal: 'grooming'),
  ],
  'fitness': [
    PlanTemplate(key: 'fitness_walk', goal: 'fitness'),
    PlanTemplate(key: 'fitness_posture', goal: 'fitness'),
    PlanTemplate(key: 'fitness_strength', goal: 'fitness'),
  ],
  'sleep': [
    PlanTemplate(key: 'sleep_screens_off', goal: 'sleep'),
    PlanTemplate(key: 'sleep_fixed_time', goal: 'sleep'),
  ],
  'confidence': [
    PlanTemplate(key: 'confidence_win', goal: 'confidence'),
    PlanTemplate(key: 'confidence_stretch', goal: 'confidence'),
  ],
};

/// Lookup by stable task key.
final Map<String, PlanTemplate> planTemplatesByKey = {
  waterTemplate.key: waterTemplate,
  for (final list in planTemplatesByGoal.values)
    for (final t in list) t.key: t,
};
