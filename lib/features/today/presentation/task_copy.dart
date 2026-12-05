import 'package:aurenmax/l10n/app_localizations.dart';

(String, String) taskCopy(AppLocalizations l10n, String key) => switch (key) {
  'water' => (l10n.taskWaterTitle, l10n.taskWaterWhy),
  'skin_morning' => (l10n.taskSkinMorningTitle, l10n.taskSkinMorningWhy),
  'skin_evening' => (l10n.taskSkinEveningTitle, l10n.taskSkinEveningWhy),
  'skin_sunscreen' => (l10n.taskSkinSunscreenTitle, l10n.taskSkinSunscreenWhy),
  'hair_scalp' => (l10n.taskHairScalpTitle, l10n.taskHairScalpWhy),
  'hair_style' => (l10n.taskHairStyleTitle, l10n.taskHairStyleWhy),
  'grooming_check' => (l10n.taskGroomingCheckTitle, l10n.taskGroomingCheckWhy),
  'grooming_teeth' => (l10n.taskGroomingTeethTitle, l10n.taskGroomingTeethWhy),
  'fitness_walk' => (l10n.taskFitnessWalkTitle, l10n.taskFitnessWalkWhy),
  'fitness_posture' => (
    l10n.taskFitnessPostureTitle,
    l10n.taskFitnessPostureWhy,
  ),
  'fitness_strength' => (
    l10n.taskFitnessStrengthTitle,
    l10n.taskFitnessStrengthWhy,
  ),
  'sleep_screens_off' => (
    l10n.taskSleepScreensOffTitle,
    l10n.taskSleepScreensOffWhy,
  ),
  'sleep_fixed_time' => (
    l10n.taskSleepFixedTimeTitle,
    l10n.taskSleepFixedTimeWhy,
  ),
  'confidence_win' => (l10n.taskConfidenceWinTitle, l10n.taskConfidenceWinWhy),
  'confidence_stretch' => (
    l10n.taskConfidenceStretchTitle,
    l10n.taskConfidenceStretchWhy,
  ),
  _ => (l10n.taskUnavailable, ''),
};
