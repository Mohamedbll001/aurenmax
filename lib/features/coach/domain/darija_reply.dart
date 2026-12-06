import 'dart:convert';

const romanizedDarijaPrompt = '''
The latest message looks like Moroccan Darija written in Latin letters (Arabizi).
Use the JSON response format. Set status to "understood" only when you can
reliably identify what the user is saying, including any words that matter for
the advice. Write the reply in simple Moroccan Darija in Latin letters. You can
ask one question if the goal is clear and a practical detail is missing.
Answer directly in one or two sentences about the user's goal. Do not quote
the user's words, repeat sentences, or invent transliterated words.
"n3ess bkri" means going to sleep earlier. "nfi9 bkri" means getting up earlier.
If the meaning is uncertain, return status "unclear" and an empty reply.
Apply all safety rules to the reply.
''';

const romanizedDarijaSchema = <String, Object>{
  'type': 'object',
  'additionalProperties': false,
  'required': ['status', 'reply'],
  'properties': {
    'status': {
      'type': 'string',
      'enum': ['understood', 'unclear'],
    },
    'reply': {'type': 'string', 'maxLength': 450},
  },
};

final _arabicLetters = RegExp(r'[\u0621-\u063a\u0641-\u064a\u066e-\u06d3]');
final _latinWords = RegExp(r'[a-z0-9]+');
final _questionMark = RegExp(r'[?؟]');
final _sentenceEnd = RegExp(r'[.!?؟\n]+');
final _earlierBedtime = RegExp(
  r'^(?:bghit n3e(?:ss|s) bkri(?: kifach nbda)?|kifach (?:n9der )?n3e(?:ss|s) bkri)$',
);
final _forgetWater = RegExp(
  r'^kanensa nchreb lma(?: ila knt khdam)?(?: chno ndir)?$',
);

const _distinctWords = {
  'bghit',
  'bghiti',
  'bghina',
  'kifach',
  'kifash',
  'wach',
  'chno',
  'chnou',
  'shno',
  'shnou',
  'achno',
  'achnou',
  '3lach',
  'ch7al',
  'chhal',
  'bzaf',
  'bezzaf',
  'daba',
  'dyal',
  '3tini',
  '3afak',
  'n9der',
  'n3ess',
  'n3as',
  'n3es',
  'nfi9',
  'nfiq',
  'nchreb',
  'kanensa',
  'ch3er',
  'jarrabt',
  'jrebt',
  'ngol',
  'ma3reftch',
  'mabghitch',
  'makandirch',
  'kan7ess',
};
const _sharedWords = {
  'salam',
  'chi',
  'ila',
  'm3a',
  '7it',
  'mzyan',
  'zwina',
  'kayn',
  'bkri',
  'nbda',
};

/// Spelling varies widely. Common words shared with other languages are weak
/// signals by themselves, as are ordinary numbers, times and version strings.
bool looksLikeRomanizedDarija(String text) {
  final words = _latinTokens(text);
  if (_arabicLetters.hasMatch(text) || words.isEmpty) return false;
  return words.any(_distinctWords.contains) ||
      words.toSet().where(_sharedWords.contains).length >= 2 ||
      _greeting(words);
}

/// First-turn replies for a small set of explicit, unqualified habit requests.
/// Follow-ups and requests with extra details use the contextual model path.
String? directRomanizedDarijaReply(String input) {
  final phrase = _latinTokens(input).join(' ');
  if (_earlierBedtime.hasMatch(phrase)) {
    return 'Lyoum, 7ett telephone b3id 3lik 15 d9i9a 9bel lwe9t li bghiti tn3ess fih.';
  }
  if (_forgetWater.hasMatch(phrase)) {
    return 'Khlli 9er3a d lma f blassa katban lik. Mlli takhod pause, chreb chwya.';
  }
  return null;
}

/// Question words and greetings can identify the language without identifying
/// the request. A wellness term or a follow-up cue grounds a model attempt.
bool hasRomanizedDarijaIntent(String text, {required bool hasConversation}) {
  final words = _latinTokens(text);
  return _greeting(words) ||
      _topics(words).isNotEmpty ||
      words.any(_otherWellnessWords.contains) ||
      (hasConversation && words.any(_followUpWords.contains));
}

const _otherWellnessWords = {
  'lil',
  'telephone',
  'nchreb',
  'nchrab',
  'namchi',
  'wajh',
  'routine',
  '3ada',
  '3adat',
  'tarkiz',
  'trkez',
  'ti9a',
  'thi9a',
  'focus',
  'stress',
};
const _followUpWords = {
  'hadchi',
  'jarrabt',
  'jrebt',
  'dert',
  'mazal',
  'walakin',
};

/// Accepts plain, short, plausible Latin-letter replies from the confidence
/// path. The controller separately checks the decoded text for safety.
String? readRomanizedDarijaReply(String response, {required String input}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(response);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, dynamic> ||
      decoded.length != 2 ||
      decoded['status'] != 'understood' ||
      decoded['reply'] is! String) {
    return null;
  }

  final reply = (decoded['reply'] as String).trim();
  if (reply.isEmpty || reply.length > 450 || _arabicLetters.hasMatch(reply)) {
    return null;
  }
  final words = _latinTokens(reply);
  final inputWords = _latinTokens(input);
  if ((!words.any(_replyWords.contains) && !_greeting(words)) ||
      _questionMark.allMatches(reply).length > 1 ||
      _repeatsSentence(reply) ||
      _echoesOrLoops(words, inputWords) ||
      _changesTopic(words, inputWords)) {
    return null;
  }
  return reply;
}

enum _Topic { sleep, hydration, movement, skin, hair }

const _topicWords = <_Topic, Set<String>>{
  _Topic.sleep: {
    'n3ess',
    'n3es',
    'tn3ess',
    'n3as',
    'nfi9',
    'nfiq',
    'tnoud',
    'sleep',
    'dormir',
    'sommeil',
  },
  _Topic.hydration: {'lma', 'lmaa', 'water', 'eau', 'hydration'},
  _Topic.movement: {'nmchi', 'namchi', 'sport', 'fitness', 'walking', 'gym'},
  _Topic.skin: {'bchra', 'bechra', 'skin'},
  _Topic.hair: {'cha3r', 'ch3er', 'hair', 'cheveux'},
};

bool _changesTopic(List<String> reply, List<String> input) {
  final requested = _topics(input);
  if (requested.isEmpty) return false;
  final answered = _topics(reply);
  return answered.isEmpty || !requested.containsAll(answered);
}

Set<_Topic> _topics(List<String> words) => {
  for (final entry in _topicWords.entries)
    if (words.any(entry.value.contains)) entry.key,
};

bool _repeatsSentence(String reply) {
  final seen = <String>{};
  for (final sentence in reply.split(_sentenceEnd)) {
    final words = _latinTokens(sentence);
    if (words.length >= 3 && !seen.add(words.join(' '))) return true;
  }
  return false;
}

bool _echoesOrLoops(List<String> reply, List<String> input) {
  if (input.length >= 3 &&
      reply.length >= input.length &&
      reply.take(input.length).join(' ') == input.join(' ')) {
    return true;
  }

  final occurrences = <String, int>{};
  for (var i = 0; i + 2 < reply.length; i++) {
    final phrase = '${reply[i]} ${reply[i + 1]} ${reply[i + 2]}';
    final count = occurrences.update(
      phrase,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
    if (count >= 3) return true;
  }
  return false;
}

const _replyWords = {
  'jarrab',
  'jarreb',
  'jreb',
  'dir',
  'diri',
  'khalli',
  'khelli',
  't9der',
  't9dri',
  'bda',
  'bdai',
  'bchwiya',
  'chwiya',
  'shwiya',
  'bach',
  '7awel',
  '7awli',
  'ghadi',
  'wa7ed',
  'wahed',
  'nhar',
  'mzyan',
  'safi',
  'bla',
  'kayn',
  '3likom',
  '3likoum',
  'chokran',
  'shokran',
  'mar7ba',
};

List<String> _latinTokens(String text) => [
  for (final match in _latinWords.allMatches(text.toLowerCase())) match[0]!,
];

bool _greeting(List<String> words) => switch (words) {
  ['salam'] || ['salam', '3likom'] || ['salam', 'alaykom'] => true,
  _ => false,
};
