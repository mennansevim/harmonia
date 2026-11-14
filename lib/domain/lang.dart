import '../l10n/catalogs.dart';

/// Wording language. Turkish and English are written side by side in the
/// code (`tr(turkish, english)`); every other language is a catalog keyed by
/// the English source text (STRAT-03 Faz 2.1). The app sets it from the
/// resolved locale; lesson data reads it too, so domain wording needs no
/// BuildContext.
abstract final class Lang {
  /// True for every language but Turkish: English is the base text the
  /// catalogs translate. Tests may set it directly.
  static bool en = false;

  static String _code = 'en';

  /// The catalogs in use: [translationCatalogs], replaceable in tests.
  static Map<String, Map<String, String>> catalogs = translationCatalogs;

  /// The resolved language: 'tr', 'en' or a catalog language such as 'de'.
  static String get code => en ? _code : 'tr';

  /// Switches the wording to [languageCode]; one without a catalog falls
  /// back to English.
  static void use(String languageCode) {
    en = languageCode != 'tr';
    _code = en && catalogs.containsKey(languageCode) ? languageCode : 'en';
  }

  /// Languages the app can show: the two built in, then the catalogs.
  static List<String> get supported => [
    'en',
    'tr',
    ...catalogs.keys.where((c) => c != 'en' && c != 'tr'),
  ];
}

/// A language's own name, as a picker lists it.
String languageName(String code) => switch (code) {
  'tr' => 'Türkçe',
  'en' => 'English',
  'de' => 'Deutsch',
  'es' => 'Español',
  'fr' => 'Français',
  'it' => 'Italiano',
  'pt' => 'Português',
  'ja' => '日本語',
  'ko' => '한국어',
  'nl' => 'Nederlands',
  'pl' => 'Polski',
  'id' => 'Bahasa Indonesia',
  _ => code,
};

/// [english] in the current catalog language, or [english] itself when the
/// catalog has no entry (or the language has no catalog).
String translateEnglish(String english, String languageCode) {
  if (languageCode == 'en') return english;
  return Lang.catalogs[languageCode]?[english] ?? english;
}

/// Picks the wording for the current [Lang].
String tr(String turkish, String english) =>
    Lang.en ? translateEnglish(english, Lang.code) : turkish;

/// A 0–1 ratio as a whole percentage: Turkish writes the sign first.
String percent(double ratio) {
  final n = (ratio * 100).round();
  return tr('%$n', '$n%');
}
