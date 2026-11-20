/// Turkish case endings for short names written with an apostrophe:
/// note names ("Do'yu dinle") and answer letters ("B'yi seç").
library;

/// How a capital letter is read aloud in Turkish ("B" is "be").
const _letterNames = {
  'A': 'a',
  'B': 'be',
  'C': 'ce',
  'Ç': 'çe',
  'D': 'de',
  'E': 'e',
  'F': 'fe',
  'G': 'ge',
  'H': 'he',
  'I': 'ı',
  'İ': 'i',
  'J': 'je',
  'K': 'ke',
  'L': 'le',
  'M': 'me',
  'N': 'ne',
  'O': 'o',
  'Ö': 'ö',
  'P': 'pe',
  'R': 're',
  'S': 'se',
  'Ş': 'şe',
  'T': 'te',
  'U': 'u',
  'Ü': 'ü',
  'V': 've',
  'Y': 'ye',
  'Z': 'ze',
};

const _vowels = 'aeıioöuü';

/// [word] with the accusative ending: "Do" → "Do'yu", "Sol" → "Sol'u",
/// "Fa" → "Fa'yı", "B" → "B'yi".
///
/// Returns null when the word does not end in a plain letter ("Do♯",
/// "Büyük 2'li"): such names read awkwardly with a suffix, so the caller
/// should word the sentence another way.
String? turkishAccusative(String word) {
  final w = word.trim();
  if (w.isEmpty || w.contains("'")) return null;
  final spoken = _letterNames[w] ?? w.toLowerCase();
  final last = spoken[spoken.length - 1];
  if (!RegExp(r'[a-zçğıöşü]').hasMatch(last)) return null;
  String? vowel;
  for (var i = spoken.length - 1; i >= 0; i--) {
    if (_vowels.contains(spoken[i])) {
      vowel = spoken[i];
      break;
    }
  }
  if (vowel == null) return null;
  final ending = switch (vowel) {
    'a' || 'ı' => 'ı',
    'e' || 'i' => 'i',
    'o' || 'u' => 'u',
    _ => 'ü',
  };
  final buffer = _vowels.contains(last) ? 'y' : '';
  return "$w'$buffer$ending";
}
