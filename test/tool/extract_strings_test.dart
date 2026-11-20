import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/extract_strings.dart';

void main() {
  test('reads two literals, adjacent parts, escapes and a trailing comma', () {
    const src = r"""
      tr('Bugün', 'Today');
      tr(
        'Uzun ' 'metin',
        'Long ' "text",
      );
      tr('Şefin', 'The conductor\'s');
    """;
    final r = StringReport()..addSource('x.dart', src);
    expect(r.entries.keys, ['Today', 'Long text', "The conductor's"]);
    expect(r.entries['Long text']!.turkish, 'Uzun metin');
    expect(r.entries['Today']!.at, ['x.dart:1']);
    expect(r.literalCalls, 3);
  });

  test('counts interpolated and non-literal calls instead of keying them', () {
    const src = r"""
      tr('$n gün', '$n days');
      tr(name, 'Hello');
      _(x);
      foo.tr('a', 'b');
      _('Koro', 'Choir');
    """;
    final r = StringReport()..addSource('y.dart', src);
    expect(r.interpolated, 1);
    expect(r.unparsed, 1);
    expect(r.entries.keys, ['Choir']);
  });

  test('the same English text is one entry with every place listed', () {
    final r = StringReport()
      ..addSource('a.dart', "tr('Tamam', 'Done');")
      ..addSource('b.dart', "tr('Bitti', 'Done');");
    expect(r.entries, hasLength(1));
    expect(r.entries['Done']!.at, ['a.dart:1', 'b.dart:1']);
  });

  test('the CLI is read-only by default and rejects unknown options', () async {
    final path = File('tool/extract_strings.dart').absolute.path;
    final ok = await Process.run('dart', [path]);
    expect(ok.exitCode, 0);
    expect(ok.stdout, contains('Literal pairs:'));
    expect(ok.stdout, isNot(contains('Wrote')));
    final bad = await Process.run('dart', [path, '--upload']);
    expect(bad.exitCode, 64);
  });
}
