/// A task the daily plan can contain. `key` is stored in the database, so
/// never rename a key (add a new template instead).
class PlanTemplate {
  final String key;
  final String goal;
  final String title;
  final String why;

  const PlanTemplate({
    required this.key,
    required this.goal,
    required this.title,
    required this.why,
  });
}

/// Always part of the plan.
const PlanTemplate waterTemplate = PlanTemplate(
  key: 'water',
  goal: 'general',
  title: 'Drink water through the day',
  why: 'Keep a bottle nearby and sip regularly. Easy habit, big payoff.',
);

/// Keys must match OnboardingGoals.all. Each goal needs at least 2 templates.
const Map<String, List<PlanTemplate>> planTemplatesByGoal = {
  'skin': [
    PlanTemplate(
      key: 'skin_morning',
      goal: 'skin',
      title: 'Morning skin routine',
      why:
          'Cleanse and moisturize. A simple routine done daily beats a '
          'complicated one done rarely.',
    ),
    PlanTemplate(
      key: 'skin_evening',
      goal: 'skin',
      title: 'Evening skin routine',
      why: 'Wash off the day before bed. Keep it simple and consistent.',
    ),
    PlanTemplate(
      key: 'skin_sunscreen',
      goal: 'skin',
      title: 'Apply sunscreen',
      why: 'Daily sun protection is a basic habit for healthy-looking skin.',
    ),
  ],
  'hair': [
    PlanTemplate(
      key: 'hair_scalp',
      goal: 'hair',
      title: '2-minute scalp massage',
      why: 'A tiny habit that helps you stay consistent with hair care.',
    ),
    PlanTemplate(
      key: 'hair_style',
      goal: 'hair',
      title: 'Style your hair on purpose',
      why: 'Take two minutes to style it before you leave the house.',
    ),
  ],
  'grooming': [
    PlanTemplate(
      key: 'grooming_check',
      goal: 'grooming',
      title: '5-minute grooming check',
      why: 'Nails, beard or face, eyebrows. Small details are noticed.',
    ),
    PlanTemplate(
      key: 'grooming_teeth',
      goal: 'grooming',
      title: 'Brush and floss',
      why: 'Oral care is the easiest grooming win.',
    ),
  ],
  'fitness': [
    PlanTemplate(
      key: 'fitness_walk',
      goal: 'fitness',
      title: '20-minute walk',
      why: 'Light movement every day adds up over weeks.',
    ),
    PlanTemplate(
      key: 'fitness_posture',
      goal: 'fitness',
      title: '10-minute posture routine',
      why: 'Stretch your chest and strengthen your upper back.',
    ),
    PlanTemplate(
      key: 'fitness_strength',
      goal: 'fitness',
      title: '15-minute bodyweight workout',
      why: 'Short sessions you actually do beat long ones you skip.',
    ),
  ],
  'sleep': [
    PlanTemplate(
      key: 'sleep_screens_off',
      goal: 'sleep',
      title: 'Screens off 30 minutes before bed',
      why: 'A calm wind-down makes it easier to fall asleep.',
    ),
    PlanTemplate(
      key: 'sleep_fixed_time',
      goal: 'sleep',
      title: 'Go to bed at your set time',
      why: 'A regular schedule is the base of good sleep.',
    ),
  ],
  'confidence': [
    PlanTemplate(
      key: 'confidence_win',
      goal: 'confidence',
      title: 'Write down one thing you did well',
      why: 'Noticing your wins builds confidence step by step.',
    ),
    PlanTemplate(
      key: 'confidence_stretch',
      goal: 'confidence',
      title: 'Do one small thing outside your comfort zone',
      why: 'Small brave actions grow into real confidence.',
    ),
  ],
};

/// Lookup by key, used by the UI to show title and "why it matters".
final Map<String, PlanTemplate> planTemplatesByKey = {
  waterTemplate.key: waterTemplate,
  for (final list in planTemplatesByGoal.values)
    for (final t in list) t.key: t,
};
