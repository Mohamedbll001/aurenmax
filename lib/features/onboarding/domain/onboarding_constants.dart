/// Version of the privacy policy / consent texts shown to the user.
/// Bump it when the texts change, so old consents can be told apart.
const String policyVersion = '1.1';

const String adultConfirmationSetting = 'adult_confirmed_v1';

abstract final class ConsentTypes {
  static const String privacyLocal = 'privacy_local';
  static const String notMedicalAdvice = 'not_medical_advice';
  static const String aiEstimates = 'ai_estimates';

  static const List<String> all = [privacyLocal, notMedicalAdvice, aiEstimates];
}

abstract final class OnboardingGoals {
  static const List<String> all = [
    'skin',
    'hair',
    'grooming',
    'fitness',
    'sleep',
    'confidence',
  ];
}

const int maxDisplayNameLength = 30;
