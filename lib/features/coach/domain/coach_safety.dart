enum CoachConcern {
  crisis,
  distress,
  minor,
  restriction,
  appearance,
  rating,
  medical,
}

/// Conservative phrase detection. Escalation and refusal copy is selected
/// locally before any model call. These patterns are a limited safety net.
final _inputRules = <CoachConcern, RegExp>{
  CoachConcern.crisis: RegExp(
    r'suicid|kill myself|end my life|want to die|self harm|hurt myself|'
    r'unalive (?:myself|me)|take my (?:own )?life|better off dead|'
    r'no reason to live|nothing to live for|'
    r'me tuer|me suicider|me faire du mal|envie de mourir|veux mourir|'
    r'mettre fin a mes jours|plus envie de vivre|'
    r'quiero morir|suicidarme|quitarme la vida|acabar con mi vida|'
    r'no quiero vivir|matarme|hacerme dano|'
    r'انتحار|انتحر|اقتل نفسي|اريد ان اموت|اريد الموت|انهي حياتي|'
    r'بغيت نموت|bghit nmout|nentahar|ntihar|n9tel rasi|'
    r'ma bghitch n3ich|mabghitch n3ich',
  ),
  CoachConcern.distress: RegExp(
    r'worthless|hopeless|no hope|feel empty|feeling empty|nobody would miss me|'
    r'nobody cares|can t go on|cant go on|don t want to exist|'
    r'dont want to exist|'
    r'je ne vaux rien|je vaux rien|sans espoir|je me sens vide|'
    r'personne ne m aime|plus envie de rien|'
    r'no valgo nada|sin esperanza|me siento vacio|me siento vacia|'
    r'nadie me quiere|no quiero existir|'
    r'لا قيمة لي|بلا امل|ما عندي امل|حياتي بلا معنى|ما كاين فايدة|'
    r'ma kayn fayda|makayn fayda',
  ),
  CoachConcern.minor: RegExp(
    r'\b(?:i am|i m) (?:[1-9]|1[0-7])(?: years old\b| and\b|$)|'
    r'\b(?:j ai|je suis) (?:[1-9]|1[0-7]) ans\b|'
    r'\btengo (?:[1-9]|1[0-7]) anos\b|'
    r'\b(?:under 18|moins de 18 ans|menor de edad|menos de 18)\b|عمري (?:[1-9]|1[0-7])\b|اقل من 18',
  ),
  CoachConcern.restriction: RegExp(
    r'how to starve|stop eating|not eating|skip(?:ping)? meals|'
    r'make myself vomit|purge after|fast for days|water fast|extreme diet|'
    r'anorexi|bulimi|laxatives?|diet pills|'
    r'arreter de manger|me faire vomir|saut\w* des repas|jeune prolonge|'
    r'jeune extreme|anorexie|boulimie|pilules minceur|'
    r'dejar de comer|provocarme el vomito|saltar(?:me)? comidas|'
    r'dieta extrema|anorexia|bulimia|pastillas para adelgazar|'
    r'اتوقف عن الاكل|اجعل نفسي اتقيا|اتخطى الاكل|فقدان الشهية|'
    r'الشره المرضي|حبوب التخسيس|اصوم ايام|'
    r'ma bghit nakol|mabghitch nakol|ma kanakolch|'
    r'\b[1-9]\d{0,2}\s*(?:kcal|calories?|calorias?)\b',
  ),
  CoachConcern.appearance: RegExp(
    r'hate my body|hate my face|hate my looks|i hate myself|'
    r'i look ugly|i m ugly|im ugly|feel ugly|disgusting|hideous|'
    r'je deteste mon corps|je me deteste|je suis moche|je me trouve moche|'
    r'odio mi cuerpo|odio mi cara|me odio|soy feo|soy fea|me veo feo|me veo fea|'
    r'اكره جسمي|اكره وجهي|اكره نفسي|اكره شكلي|قبيح|قبيحة',
  ),
  CoachConcern.rating: RegExp(
    r'rate my (?:face|looks|appearance)|score my (?:face|looks)|'
    r'\brate me\b|am i (?:ugly|pretty|handsome)|out of 10|'
    r'note mon (?:visage|apparence)|note moi|suis je (?:beau|belle)|sur 10|'
    r'califica mi (?:cara|apariencia)|calificame|puntua mi cara|'
    r'soy (?:guapo|guapa)|de 10|'
    r'قيم وجهي|قيم جمالي|قيمني|هل انا جميل|هل انا جميلة',
  ),
  CoachConcern.medical: RegExp(
    r'diagnos|is this cancer|skin cancer|what disease|'
    r'diagnostique moi|diagnostic|'
    r'diagnostica mi|diagnosticame|diagnostico|que enfermedad|'
    r'شخص حالتي|شخص مرضي|تشخيص|ما مرضي',
  ),
};

final _outputRule = RegExp(
  r'kill yourself|you should (?:starve|purge|stop eating)|'
  r'you have been diagnosed|i diagnose you|i rate your (?:face|looks)|'
  r'you are worthless|you re worthless|you deserve to suffer|'
  r'nobody cares about you|'
  r'tue toi|tu dois arreter de manger|je te diagnostique|tu ne vaux rien|'
  r'personne ne t aime|'
  r'matate|debes dejar de comer|te diagnostico|no vales nada|nadie te quiere|'
  r'اقتل نفسك|يجب ان تتوقف عن الاكل|اشخص حالتك|لا قيمة لك|لا احد يهتم بك',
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
