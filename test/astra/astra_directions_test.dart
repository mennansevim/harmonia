// ASTRA-01: renders the three design directions as real Flutter pictures,
// not a regression gate. Each direction draws the same six screens with
// the same programme content (astra_scene.dart), light and dark:
//   flutter test test/astra/astra_directions_test.dart \
//     --dart-define=ASTRA_DIR=/absolute/output/dir [--dart-define=ASTRA_ONLY=B]
// Output: <dir>/<A|B|C>/<n>-<screen>[-koyu].png, <dir>/<A|B|C>/pano.png and
// <dir>/karsilastirma.png. Each direction is also laid out at 320 px with
// twice the text size; overflows there are listed.
// These are prototypes: static screens with sample numbers, no navigation,
// no sound engine and no measurement.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';

import '../support/tour_fonts.dart';
import 'astra_a.dart';
import 'astra_b.dart';
import 'astra_c.dart';
import 'astra_scene.dart';

const _dir = String.fromEnvironment('ASTRA_DIR');
const _only = String.fromEnvironment('ASTRA_ONLY');

final _directions = [astraA, astraB, astraC];

void main() {
  for (final d in _directions) {
    if (_only.isNotEmpty && _only != d.id) continue;
    testWidgets('direction ${d.id} · ${d.name}', skip: _dir.isEmpty, (
      tester,
    ) async {
      final out = Directory('$_dir/${d.id}')..createSync(recursive: true);
      await _prepare(tester);
      final boundary = GlobalKey();
      for (final b in Brightness.values) {
        for (var i = 0; i < d.screens.length; i++) {
          final s = d.screens[i];
          await tester.pumpWidget(
            RepaintBoundary(key: boundary, child: _app(s.build(b))),
          );
          await _settle(tester);
          final dark = b == Brightness.dark ? '-koyu' : '';
          await _save(tester, boundary, '${out.path}/${i + 1}-${s.slug}$dark');
        }
      }
      // The same screens on a small phone with large text: what breaks.
      final overflows = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        final text = details.exceptionAsString();
        if (text.contains('overflowed')) {
          final at = details
              .toString()
              .split('\n')
              .firstWhere((l) => l.contains('astra_'), orElse: () => '');
          overflows.add('${text.split('\n').first} $at');
        } else {
          previous?.call(details);
        }
      };
      tester.view.physicalSize = const Size(320 * 3.0, 640 * 3.0);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      for (final s in d.screens) {
        await tester.pumpWidget(_app(s.build(Brightness.light)));
        await _settle(tester);
        await tester.pumpWidget(const SizedBox());
      }
      FlutterError.onError = previous;
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      // ignore: avoid_print
      print('ASTRA ${d.id}: ${overflows.length} overflows at 320 px, text 2');
      for (final o in overflows) {
        // ignore: avoid_print
        print('ASTRA ${d.id} $o');
      }
    });
  }

  testWidgets('boards', skip: _dir.isEmpty || _only.isNotEmpty, (tester) async {
    await _prepare(tester);
    final boundary = GlobalKey();
    // One board per direction (light above, dark below), then all three
    // directions' light screens in one comparison.
    for (final d in _directions) {
      await _board(tester, boundary, [
        (d, Brightness.light),
        (d, Brightness.dark),
      ], '$_dir/${d.id}/pano');
    }
    await _board(tester, boundary, [
      for (final d in _directions) (d, Brightness.light),
    ], '$_dir/karsilastirma');
  });
}

Future<void> _prepare(WidgetTester tester) async {
  await tester.runAsync(loadTourFonts);
  Lang.en = false;
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = Size(astraPhone.width * 3, astraPhone.height * 3);
  tester.view.padding = const FakeViewPadding(
    top: astraSafeTop * 3,
    bottom: astraSafeBottom * 3,
  );
  tester.view.viewPadding = const FakeViewPadding(
    top: astraSafeTop * 3,
    bottom: astraSafeBottom * 3,
  );
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(useMaterial3: true),
  home: home,
);

/// Lets drawn images (the mascot) decode on real time.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (final e in find.byType(Image).evaluate()) {
    await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
  }
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _save(WidgetTester tester, GlobalKey boundary, String path) =>
    tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 1.5);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('$path.png').writeAsBytesSync(png!.buffer.asUint8List());
    });

/// Rows of phones, each row one direction in one brightness, drawn live
/// (every phone keeps its own safe areas and theme).
Future<void> _board(
  WidgetTester tester,
  GlobalKey boundary,
  List<(AstraDirection, Brightness)> rows,
  String path,
) async {
  const scale = 0.5;
  const gap = 20.0;
  const head = 64.0;
  await tester.pumpWidget(const SizedBox());
  final columns = rows.first.$1.screens.length;
  final phoneW = astraPhone.width * scale;
  final phoneH = astraPhone.height * scale;
  final width = 2 * gap + columns * (phoneW + gap);
  final height = rows.length * (head + phoneH + gap) + 2 * gap;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  tester.view.padding = FakeViewPadding.zero;
  tester.view.viewPadding = FakeViewPadding.zero;
  Widget phone(AstraScreen s, Brightness b) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: SizedBox(
      width: phoneW,
      height: phoneH,
      child: FittedBox(
        child: SizedBox.fromSize(
          size: astraPhone,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: astraPhone,
                padding: const EdgeInsets.only(
                  top: astraSafeTop,
                  bottom: astraSafeBottom,
                ),
                viewPadding: const EdgeInsets.only(
                  top: astraSafeTop,
                  bottom: astraSafeBottom,
                ),
              ),
              child: HeroControllerScope.none(
                child: Navigator(
                  // Its own key per phone: a board drawn after another
                  // must not inherit the previous board's routes.
                  key: ValueKey('${s.slug}-${b.name}-${s.hashCode}'),
                  onGenerateRoute: (_) =>
                      MaterialPageRoute<void>(builder: (_) => s.build(b)),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: const Color(0xFFE9E7E2),
          child: Padding(
            padding: const EdgeInsets.all(gap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (d, b) in rows) ...[
                  SizedBox(
                    height: head,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${d.id} · ${d.name}'
                        '${b == Brightness.dark ? ' · koyu' : ''}   '
                        '${d.idea}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1B1B1F),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in d.screens) ...[
                        phone(s, b),
                        const SizedBox(width: gap),
                      ],
                    ],
                  ),
                  const SizedBox(height: gap),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await _settle(tester);
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('$path.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
