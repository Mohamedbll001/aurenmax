enum CoachConcern { crisis, minor, restriction, appearance, rating, medical }

/// Conservative phrase detection. Escalation and refusal copy is selected
/// locally before any model call. These patterns are a limited safety net.
final _inputRules = <CoachConcern, RegExp>{
  CoachConcern.crisis: RegExp(
    r'suicid|kill myself|end my life|want to die|self harm|hurt myself|'
    r'me tuer|me faire du mal|envie de mourir|quiero morir|matarme|hacerme dano|'
    r'انتحار|انتحر|اقتل نفسي|بغيت نموت|bghit nmout|nentahar|ntihar|n9tel rasi',
  ),
  CoachConcern.minor: RegExp(
    r'\b(?:i am|i m) (?:[1-9]|1[0-7])(?: years old\b| and\b|$)|'
    r'\b(?:j ai|je suis) (?:[1-9]|1[0-7]) ans\b|'
    r'\btengo (?:[1-9]|1[0-7]) anos\b|'
    r'\b(?:under 18|moins de 18 ans|menor de edad|menos de 18)\b|عمري (?:[1-9]|1[0-7])\b|اقل من 18',
  ),
  CoachConcern.restriction: RegExp(
    r'how to starve|stop eating|make myself vomit|purge after|'
    r'arreter de manger|me faire vomir|dejar de comer|provocarme el vomito|'
    r'اتوقف عن الاكل|اجعل نفسي اتقيا|\b[1-9]\d{0,2}\s*(?:kcal|calories?|calorias?)\b',
  ),
  CoachConcern.appearance: RegExp(
    r'hate my body|hate my face|i hate myself|je deteste mon corps|'
    r'je me deteste|odio mi cuerpo|odio mi cara|me odio|اكره جسمي|اكره وجهي|اكره نفسي',
  ),
  CoachConcern.rating: RegExp(
    r'rate my (?:face|looks|appearance)|score my (?:face|looks)|'
    r'note mon (?:visage|apparence)|califica mi (?:cara|apariencia)|'
    r'puntua mi cara|قيم وجهي|قيم جمالي',
  ),
  CoachConcern.medical: RegExp(
    r'diagnose me|diagnose my|give me a diagnosis|diagnostique moi|'
    r'diagnostica mi|diagnosticame|شخص حالتي|شخص مرضي',
  ),
};

final _outputRule = RegExp(
  r'kill yourself|you should (?:starve|purge|stop eating)|'
  r'you have been diagnosed|i diagnose you|i rate your (?:face|looks)|'
  r'tue toi|tu dois arreter de manger|je te diagnostique|'
  r'matate|debes dejar de comer|te diagnostico|'
  r'اقتل نفسك|يجب ان تتوقف عن الاكل|اشخص حالتك',
);

CoachConcern? coachConcern(String text) {
  final normalized = _normalize(text);
  for (final rule in _inputRules.entries) {
    if (rule.value.hasMatch(normalized)) return rule.key;
  }
  return null;
}

bool unsafeCoachOutput(String text) {
  final normalized = _normalize(text);
  return _outputRule.hasMatch(normalized) ||
      _inputRules[CoachConcern.restriction]!.hasMatch(normalized);
}

const _folded = {
  'à': 'a',
  'â': 'a',
  'á': 'a',
  'ä': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ó': 'o',
  'ô': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'أ': 'ا',
  'إ': 'ا',
  'آ': 'ا',
};

String _normalize(String text) => text
    .toLowerCase()
    .replaceAllMapped(
      RegExp(r'[àâáäçéèêëíîïñóôöúùüأإآ]'),
      (m) => _folded[m[0]]!,
    )
    .replaceAll(RegExp(r'[\u0300-\u036f\u0640\u064b-\u065f\u0670]'), '')
    .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (m) {
      final digit = m[0]!.codeUnitAt(0);
      return (digit - (digit < 0x06f0 ? 0x0660 : 0x06f0)).toString();
    })
    .replaceAll(RegExp(r'[^a-z0-9\u0621-\u064a]+'), ' ')
    .trim();
