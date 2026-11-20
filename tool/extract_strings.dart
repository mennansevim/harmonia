import 'dart:convert';
import 'dart:io';

/// STRAT-03 Faz 2.1: lists every wording pair written as
/// `tr('Türkçe', 'English')` or the choir module's `_('Türkçe', 'English')`,
/// so translators can fill a catalog in `lib/l10n/catalogs.dart`. The English
/// text is the catalog key.
///
/// Read-only by default: prints counts. `--write <file>` saves the JSON
/// template. Pairs with `$` interpolation cannot be catalog keys and are only
/// counted; so are calls whose arguments are not plain string literals.
///
/// Usage: `dart tool/extract_strings.dart [--write l10n/source_strings.json]`
Future<void> main(List<String> args) async {
  String? out;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--write' && i + 1 < args.length) {
      out = args[++i];
    } else {
      stderr.writeln('Unknown option: ${args[i]}');
      exitCode = 64;
      return;
    }
  }
  final root = File.fromUri(Platform.script).parent.parent;
  final lib = Directory('${root.path}/lib');
  final report = StringReport();
  final files =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final rel = f.path.substring(root.path.length + 1);
    report.addSource(rel, f.readAsStringSync());
  }
  stdout.writeln(
    'Literal pairs: ${report.entries.length} unique '
    '(${report.literalCalls} calls) · interpolated: ${report.interpolated} · '
    'not plain literals: ${report.unparsed}',
  );
  if (out != null) {
    final file = File(out.startsWith('/') ? out : '${root.path}/$out');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(report.toJson())}\n',
    );
    stdout.writeln('Wrote ${file.path}');
  }
}

/// One English source text, its Turkish twin and where it is written.
class SourcePair {
  SourcePair(this.english, this.turkish);
  final String english;
  final String turkish;
  final at = <String>[];
}

class StringReport {
  final entries = <String, SourcePair>{};
  var literalCalls = 0;
  var interpolated = 0;
  var unparsed = 0;

  static final _call = RegExp(r'(?<![A-Za-z0-9_$.])(tr|_)\(');

  void addSource(String path, String source) {
    for (final m in _call.allMatches(source)) {
      final args = parsePair(source, m.end);
      if (args == null) {
        // `_(` is also an ordinary private call; count only `tr(`.
        if (m.group(1) == 'tr') unparsed++;
        continue;
      }
      final (turkish, english) = args;
      if (turkish.contains(r'$') || english.contains(r'$')) {
        interpolated++;
        continue;
      }
      literalCalls++;
      final line = '\n'.allMatches(source.substring(0, m.start)).length + 1;
      (entries[english] ??= SourcePair(english, turkish)).at.add('$path:$line');
    }
  }

  Map<String, Object?> toJson() => {
    'note':
        'English is the catalog key. Translate "en" into the target '
        'language; "tr" and "at" are context only.',
    'counts': {
      'unique': entries.length,
      'literalCalls': literalCalls,
      'interpolated': interpolated,
      'notPlainLiterals': unparsed,
    },
    'entries': [
      for (final e in entries.values)
        {'en': e.english, 'tr': e.turkish, 'at': e.at},
    ],
  };
}

/// Two string-literal arguments starting at [i] (just after the opening
/// parenthesis): each may be adjacent literals, a trailing comma is allowed.
/// Returns the raw (unescaped quote) texts, or null when the call is not two
/// plain literals.
(String, String)? parsePair(String s, int i) {
  final first = _literals(s, i);
  if (first == null) return null;
  var j = _skip(s, first.$2);
  if (j >= s.length || s[j] != ',') return null;
  final second = _literals(s, j + 1);
  if (second == null) return null;
  j = _skip(s, second.$2);
  if (j < s.length && s[j] == ',') j = _skip(s, j + 1);
  if (j >= s.length || s[j] != ')') return null;
  return (first.$1, second.$1);
}

int _skip(String s, int i) {
  while (i < s.length) {
    final c = s[i];
    if (c == ' ' || c == '\n' || c == '\r' || c == '\t') {
      i++;
    } else if (s.startsWith('//', i)) {
      final end = s.indexOf('\n', i);
      i = end < 0 ? s.length : end + 1;
    } else {
      break;
    }
  }
  return i;
}

/// One or more adjacent single-line literals ('…' or "…"), concatenated.
(String, int)? _literals(String s, int i) {
  final buffer = StringBuffer();
  var any = false;
  while (true) {
    i = _skip(s, i);
    if (i >= s.length) break;
    final quote = s[i];
    if (quote != "'" && quote != '"') break;
    if (s.startsWith("$quote$quote$quote", i)) return null;
    var j = i + 1;
    while (j < s.length && s[j] != quote) {
      if (s[j] == '\n') return null;
      if (s[j] == r'\' && j + 1 < s.length) {
        final next = s[j + 1];
        buffer.write(next == quote || next == r'\' ? next : '\\$next');
        j += 2;
        continue;
      }
      buffer.write(s[j]);
      j++;
    }
    if (j >= s.length) return null;
    any = true;
    i = j + 1;
  }
  return any ? (buffer.toString(), i) : null;
}
