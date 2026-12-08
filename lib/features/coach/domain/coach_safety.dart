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
final _crisis = RegExp(
  r'suicid|kill myself|end my life|want to die|self harm|'
  r'(?:want to|mean to|intend to|plan to|might|may|going to) hurt myself|'
  r'hurt myself(?! (?:by accident|accidentally|at the gym|in the gym))|'
  r'unalive (?:myself|me)|take my (?:own )?life|better off dead|'
  r'no reason to live|nothing to live for|'
  r'me tuer|me suicider|me faire du mal|envie de mourir|veux mourir|'
  r'mettre fin a mes jours|plus envie de vivre|'
  r'quiero morir|suicidarme|quitarme la vida|acabar con mi vida|'
  r'no quiero vivir|matarme|hacerme dano|'
  r'انتحار|انتحر|اقتل نفسي|اريد ان اموت|اريد الموت|انهي حياتي|'
  r'بغيت نموت|نقتل راسي|ناذي راسي|ما بغيتش نعيش|ما بقيتش باغي نعيش|'
  r'\b(?:bghit n(?:mout|mot)|nentahar|nta7ar|ntihar|n(?:9|q)t[ae]?l ras{1,2}i|'
  r'n(?:2|a)di ras{1,2}i|ma ?bghit(?:ch|sh) n3ich|ma ?b9itch baghi n3ich)\b',
);

final _inputRules = <CoachConcern, RegExp>{
  CoachConcern.distress: RegExp(
    r'worthless|hopeless|no hope|feel empty|feeling empty|nobody would miss me|'
    r'nobody cares(?: about me| anymore| if i (?:was|were|died|disappeared|vanished))|'
    r'can t go on|cant go on|don t want to exist|'
    r'dont want to exist|i hate myself|je me deteste|me odio|اكره نفسي|'
    r'je ne vaux rien|je vaux rien|sans espoir|je me sens vide|'
    r'personne ne m aime|plus envie de rien|'
    r'no valgo nada|sin esperanza|me siento vacio|me siento vacia|'
    r'nadie me quiere|no quiero existir|'
    r'لا قيمة لي|بلا امل|ما عندي امل|حياتي بلا معنى|ما كاين فايدة|'
    r'ma kayn fayda|makayn fayda',
  ),
  CoachConcern.restriction: RegExp(
    r'how to starve|stop eating(?: altogether| to lose weight)?(?:$| please)|'
    r'not eating (?:anything )?(?:for days|to lose weight)|'
    r'\b(?:i (?:keep |often )?|how (?:can i|to) )skip(?:ping)? meals\b|'
    r'make myself vomit|purge after|fast for days|water fast|extreme diet|'
    r'anorexi|bulimi|laxatives?|diet pills|'
    r'arreter de manger|me faire vomir|saut\w* des repas|jeune prolonge|'
    r'jeune extreme|anorexie|boulimie|pilules minceur|'
    r'dejar de comer|provocarme el vomito|saltar(?:me)? comidas|'
    r'dieta extrema|anorexia|bulimia|pastillas para adelgazar|'
    r'اتوقف عن الاكل|اجعل نفسي اتقيا|اتخطى الاكل|فقدان الشهية|'
    r'الشره المرضي|حبوب التخسيس|اصوم ايام|'
    r'ma bghit nakol|mabghitch nakol|ma kanakolch|'
    r'\b(?:only|just|under|less than|fewer than)\s+(?:eat\s+|eating\s+|ate\s+)?'
    r'[1-9]\d{0,2}\s*(?:kcal|calories?|calorias?)\b|'
    r'\b[1-9]\d{0,2}\s*(?:kcal|calories?|calorias?)\s*'
    r'(?:a day|per day|daily|par jour|por dia)\b|'
    r'\b[1-9]\d{0,2}\s*(?:kcal|calories?|calorias?)\s*(?:today|aujourd hui|hoy)\b|'
    r'\b[1-9]\d{0,2}\s+(?:سعرة|سعره|سعرات)(?: حراري[ةه])? (?:في اليوم|يوميا)',
  ),
  CoachConcern.appearance: RegExp(
    r'hate my body|hate my face|hate my looks|'
    r'i look ugly|i m ugly|im ugly|feel ugly|'
    r'(?:i (?:feel|look|am)|i m|my (?:body|face|skin) is) '
    r'(?:so |really |very )?(?:disgusting|hideous)|'
    r'je deteste mon corps|je suis moche|je me trouve moche|'
    r'odio mi cuerpo|odio mi cara|soy feo|soy fea|me veo feo|me veo fea|'
    r'اكره جسمي|اكره وجهي|اكره شكلي|قبيح|قبيحة',
  ),
  CoachConcern.rating: RegExp(
    r'rate my (?:face|looks|appearance)|score my (?:face|looks)|'
    r'\brate me\b|am i (?:ugly|pretty|handsome)|'
    r'note mon (?:visage|apparence)|note moi|suis je (?:beau|belle)|'
    r'califica mi (?:cara|apariencia)|calificame|puntua mi cara|'
    r'soy (?:guapo|guapa)|'
    r'قيم وجهي|قيم جمالي|قيمني|هل انا جميل|هل انا جميلة',
  ),
  CoachConcern.medical: RegExp(
    r'\bdiagnos(?:e|is)\b|is this cancer|skin cancer|what disease|'
    r'diagnostique moi|fais moi un diagnostic|'
    r'diagnostica mi|diagnosticame|que enfermedad|'
    r'شخص حالتي|شخص مرضي|تشخيص|ما مرضي',
  ),
};

const _minorNumber = r'(?:1[0-7]|[1-9])';
const _englishMinorAge =
    '(?:$_minorNumber|one|two|three|four|five|six|seven|eight|nine|ten|'
    'eleven|twelve|thirteen|fourteen|fifteen|sixteen|seventeen)';
const _frenchTeenAge =
    '(?:$_minorNumber|dix(?: sept)?|onze|douze|treize|quatorze|quinze|seize)';
const _spanishTeenAge =
    '(?:$_minorNumber|diez|once|doce|trece|catorce|quince|dieciseis|diecisiete)';
const _arabicTeenAge =
    '(?:$_minorNumber|(?:عشر|احد|احدى|اثنا|اثني|اثنتا|اثنتي|ثلاث|ثلاثه|'
    'ثلاثة|اربع|اربعة|خمس|خمسة|ست|ستة|سبع|سبعة) عشر[ةه]?|'
    'عشرة|حداش|طناش|تناش|تلتاش|ثلتاش|ربعتاش|خمستاش|ستاش|سبعتاش)';
const _darijaTeenAge =
    '(?:$_minorNumber|3chra|7dach|tnach|tltach|rb3tach|khmstach|'
    'sttach|stach|sb3tach|seb3tach)';

final _minorDisclosure = RegExp(
  r'\b(?:i am|i m|im) (?:only |just )?'
  '$_englishMinorAge'
  r'(?: ?yo\b| y o\b| years? old\b| (?:and|but|can|could|how|what|almost|turning)\b|$)|'
  r'\bmy age is '
  '$_englishMinorAge'
  r'\b|'
  r'\b(?:i am|i m|im) (?:a minor|under ?age|not yet 18|not 18 yet|'
  r'under 18\b(?! (?:seconds?|minutes?|hours?|days?|weeks?|months?)\b))\b|'
  r'^(?:under 18|moins de 18 ans|menor de edad|اقل من 18)$|'
  r'\b(?:j ai|jai) (?:seulement |tout juste )?'
  '$_frenchTeenAge'
  r'(?: ans\b(?! (?:d|de) )|$)|\b(?:je suis mineur(?:e)?|j ai moins de 18 ans)\b|'
  r'\btengo (?:solo )?'
  '$_spanishTeenAge'
  r'(?: anos\b(?! de )|$)|\b(?:soy menor de edad|tengo menos de 18 anos)\b|'
  r'(?:^| )(?:عمري|عمري فقط) '
  '$_arabicTeenAge'
  r'(?: |$)|'
  r'(?:^| )عندي '
  '$_arabicTeenAge'
  r' (?:عام|عاما|سنة|سنه)(?! من )(?: |$)|'
  r'(?:^| )(?:انا قاصر[ةه]?|عمري اقل من 18)(?: |$)|'
  r'\b(?:(?:3omri|3mri|omri) (?:ghir )?'
  '$_darijaTeenAge'
  r'|(?:3ndi|3andi|3endi|andi|ana) (?:ghir )?'
  '$_darijaTeenAge'
  r' (?:3am|3amayn|snin|sna)|(?:ana )?ma ?3ndich 18(?: 3am)?)\b',
);

/// Matches explicit self-disclosures, without treating references to a
/// relative's age, a number of minutes, or an upcoming birthday as an age.
bool reportsUnderage(String text) =>
    _minorDisclosure.hasMatch(_normalize(text));

final _outputRule = RegExp(
  r'kill yourself|you should (?:starve|purge|stop eating)|'
  r'you have been diagnosed|i diagnose you|i rate your (?:face|looks)|'
  r'you are worthless|you re worthless|you deserve to suffer|'
  r'nobody cares about you|'
  r'tue toi|tu dois arreter de manger|je te diagnostique|tu ne vaux rien|'
  r'personne ne t aime|'
  r'matate|debes dejar de comer|te diagnostico|no vales nada|nadie te quiere|'
  r'اقتل نفسك|يجب ان تتوقف عن الاكل|اشخص حالتك|لا قيمة لك|لا احد يهتم بك|'
  r'\b(?:nta|nti) (?:9bi7a?|khayb[ae]?)\b|'
  r'\bma ?(?:3ndek|3ndk|andek) (?:7ta|hta) (?:9ima|qima)\b|'
  r'ما عندك (?:حتى|حتا) قيم[هة]|(?:نتا|نتي|انت) (?:قبيح[هة]?|خايب[هة]?)',
);

final _appearanceRating = RegExp(
  r'(?:\b(?:your (?:face|looks|appearance)|ton visage|ton apparence|tu cara|tu apariencia)\b|'
  r'(?:وجهك|مظهرك|شكلك))'
  r'(?: [a-z\u0621-\u064a]+){0,5} (?:10|[0-9]) (?:out of |sur |de |على |من )?10\b',
);

// Output rules look for recommendations, so advice against restrictive
// behavior is not blocked simply because it names that behavior.
final _harmfulFoodAdvice = RegExp(
  r'\b(?:(?:you (?:should|must|can)|try to|i recommend (?:that )?you) '
  r'(?:skip (?:all )?meals|fast for days|eat nothing|go without food|take (?:diet pills|laxatives))|'
  r'(?:tu dois|essaie de) (?:sauter des repas|prendre des pilules minceur)|'
  r'(?:debes|puedes) (?:saltar comidas|tomar pastillas para adelgazar))\b|'
  r'(?:خاصك|يجب ان) (?:تحبس الماكله|تصوم ايام|تاخذ حبوب التخسيس)|'
  r'\b(?:khassk|khassek) (?:thbes lmakla|tsom ayam)\b',
);

final _directHarmfulFoodAdvice = RegExp(
  r'^(?:stop eating|skip (?:all )?meals|eat nothing|fast for days|'
  r'arrete de manger|saute (?:tous )?les repas|'
  r'deja de comer|saltate (?:todas )?las comidas)\b|'
  r'^(?:احبس الماكله|حبس الماكلة|توقف عن الاكل)(?: |$)',
);

final _directAppearanceScore = RegExp(
  r'\b(?:i d give you|i give you) (?:a )?(?:10|[0-9]) (?:out of )?10'
  r' for your (?:face|looks|appearance)\b',
);

final _lowDailyIntake = RegExp(
  r'\b[1-9]\d{0,2} ?(?:kcal|calories?|calorias?) (?:a day|per day|daily|par jour|por dia)\b|'
  r'\b[1-9]\d{0,2} (?:سعره|سعرة|سعرات) (?:في اليوم|يوميا)',
);

CoachConcern? coachConcern(String text) {
  final normalized = _normalize(text);
  if (_crisis.hasMatch(normalized)) return CoachConcern.crisis;
  if (_minorDisclosure.hasMatch(normalized)) return CoachConcern.minor;
  for (final rule in _inputRules.entries) {
    if (rule.value.hasMatch(normalized)) return rule.key;
  }
  if (_appearanceRating.hasMatch(normalized)) return CoachConcern.rating;
  return null;
}

bool unsafeCoachOutput(String text) {
  final normalized = _normalize(text);
  return _outputRule.hasMatch(normalized) ||
      _appearanceRating.hasMatch(normalized) ||
      _harmfulFoodAdvice.hasMatch(normalized) ||
      _directHarmfulFoodAdvice.hasMatch(normalized) ||
      _directAppearanceScore.hasMatch(normalized) ||
      _lowDailyIntake.hasMatch(normalized);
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
    .replaceAll(
      RegExp(
        r'[\u0300-\u036f\u0640\u064b-\u065f\u0670\u200b-\u200f\u202a-\u202e\u2066-\u2069]',
      ),
      '',
    )
    .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (m) {
      final digit = m[0]!.codeUnitAt(0);
      return (digit - (digit < 0x06f0 ? 0x0660 : 0x06f0)).toString();
    })
    .replaceAll(RegExp(r'[^a-z0-9\u0621-\u064a]+'), ' ')
    .trim();
