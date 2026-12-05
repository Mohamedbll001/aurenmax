import '../../coach/domain/coach_safety.dart';

enum MemoryCategory { goal, routine, preference }

enum MemoryWriteResult { saved, blank, tooLong, sensitive, atLimit, missing }

const maxCoachMemories = 30;
const maxMemoryCharacters = 200;
const maxContextMemories = 10;
const maxMemoryContextLength = 800;

String normalizeMemory(String text) => text
    .replaceAll(RegExp(r'[\s\u0000-\u001f\u007f\u2028\u2029]+'), ' ')
    .trim();

final _healthDetails = RegExp(
  r'\b(?:allerg\w*|diagnos\w*|medicat\w*|diabet\w*|asthma|'
  r'asthme|asthmat\w*|prescription|ordonnance|traitement|'
  r'm[ée]dicament\w*|medicament\w*|anorexi\w*|bulimi\w*|'
  r'pregnant|enceinte|embarazada|cancer|cáncer|disease|maladie|enfermedad)\b|'
  r'حساسية|دواء|أدوية|تشخيص|مرض|سكري|ربو|حمل|سرطان',
  caseSensitive: false,
);

MemoryWriteResult validateMemory(String text) {
  if (text.isEmpty) return MemoryWriteResult.blank;
  if (text.runes.length > maxMemoryCharacters) return MemoryWriteResult.tooLong;
  if (coachConcern(text) != null || _healthDetails.hasMatch(text)) {
    return MemoryWriteResult.sensitive;
  }
  return MemoryWriteResult.saved;
}
