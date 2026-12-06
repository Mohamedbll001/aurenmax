enum RoutineTime { morning, evening }

enum RoutineStep { cleanse, moisturize, sunscreen }

enum SkinObservation { similar, dry, shiny, uneven, unsure }

extension RoutineDefaults on RoutineTime {
  List<RoutineStep> get available => switch (this) {
    RoutineTime.morning => RoutineStep.values,
    RoutineTime.evening => const [RoutineStep.cleanse, RoutineStep.moisturize],
  };

  String get taskKey => switch (this) {
    RoutineTime.morning => 'skin_morning',
    RoutineTime.evening => 'skin_evening',
  };
}
