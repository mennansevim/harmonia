/// Translations beyond Turkish and English (STRAT-03 Faz 2.1).
///
/// Each catalog maps an English source text, exactly as written in the
/// second argument of `tr()` or `CT._()`, to its translation. A missing
/// entry shows the English text, so a partial catalog never breaks a screen.
/// Texts built with interpolation (`'$n days'`) cannot be looked up this way
/// and stay English until they move to placeholders (Faz 2.2).
///
/// `dart tool/extract_strings.dart` lists every literal source text for
/// translators. No catalog ships yet: a language is added here only after a
/// translation reviewed by a native-speaking singer or educator.
const translationCatalogs = <String, Map<String, String>>{};
