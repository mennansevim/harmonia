// Design-language specimen for review, not a regression gate. Draws the
// "card deck" rules of docs/DESIGN_LANGUAGE.md with the real kit widgets and
// fonts into PNG files:
//   flutter test test/trainer/design_language_sheet_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/kit.dart';
import 'package:resonia/trainer/ui/motion.dart';

import '../support/tour_fonts.dart';

const _dir = String.fromEnvironment('TOUR_DIR');

class _Sheet extends StatelessWidget {
  const _Sheet({required this.boundary, required this.children});
  final GlobalKey boundary;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: trainerTheme(),
    home: RepaintBoundary(
      key: boundary,
      child: Scaffold(
        backgroundColor: TC.canvas,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Head extends StatelessWidget {
  const _Head(this.n, this.title);
  final String n;
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text('$n  $title'.toUpperCase(), style: TT.caps),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, this.name, this.job);
  final Color color;
  final String name;
  final String job;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: TC.line),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 82, child: Text(name, style: TT.title)),
        Expanded(child: Text(job, style: TT.small)),
      ],
    ),
  );
}

void main() {
  testWidgets('design language sheet', skip: _dir.isEmpty, (tester) async {
    await tester.runAsync(loadTourFonts);
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);

    Future<void> shot(GlobalKey boundary, String name) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    // Sheet 1: what each colour is for, and the type scale.
    final first = GlobalKey();
    await tester.pumpWidget(
      _Sheet(
        boundary: first,
        children: [
          Text('KART DESTESİ · TASARIM DİLİ', style: TT.crumb),
          const SizedBox(height: 4),
          Text('Her ses bir kart', style: TT.h1),
          const _Head('1', 'Her rengin tek görevi'),
          const _Swatch(TC.primary, 'Mor', 'Marka, ana kart, birincil düğme'),
          const _Swatch(TC.sun, 'Sarı', 'Ekranın tek ana eylemi'),
          const _Swatch(TC.orange, 'Turuncu', 'Yalnız tur ve ders ilerlemesi'),
          const _Swatch(TC.green, 'Yeşil', 'Yalnız doğru, ölçüldü, tamam'),
          const _Swatch(TC.coral, 'Mercan', 'Yalnız yanlış ve mikrofon'),
          const _Swatch(TC.canvas, 'Krem', 'Zemin; kartlar beyaz'),
          const _Head('2', 'Kategori satırları (sırayla)'),
          Row(
            children: [
              for (final (i, label) in ['Nota', 'Aralık', 'Akor'].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: AppCard(
                    color: TC.deckFills[i],
                    padding: const EdgeInsets.all(12),
                    child: Text(label, style: TT.title),
                  ),
                ),
              ],
            ],
          ),
          const _Head('3', 'Yazı'),
          Text('Sayfa başlığı', style: TT.h1),
          Text('Kart başlığı', style: TT.display),
          Text('Bölüm başlığı', style: TT.section),
          Text('Satır başlığı', style: TT.title),
          Text(
            'Gövde: Inter 13. Ölçülen ve ölçülmeyen ayrı yazılır.',
            style: TT.body,
          ),
          Text('KÜÇÜK BAŞLIK · MANROPE', style: TT.caps),
          const _Head('4', 'İlerleme'),
          const ProgressBar(value: 0.38),
        ],
      ),
    );
    await shot(first, 'dil_1_renk_yazi');

    // Sheet 2: cards, buttons and note colours.
    final second = GlobalKey();
    await tester.pumpWidget(
      _Sheet(
        boundary: second,
        children: [
          const _Head('5', 'Kartlar'),
          AppCard(
            child: Text('Durum kartı: gösterir, basılmaz', style: TT.title),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: DeckCard(
                  onTap: () {},
                  child: Text('Deste kartı', style: TT.title),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DeckCard(
                  key: const ValueKey('held'),
                  onTap: () {},
                  child: Text('Basılıyken', style: TT.title),
                ),
              ),
            ],
          ),
          const _Head('6', 'Düğmeler'),
          HeroCard(
            padding: const EdgeInsets.all(16),
            child: BigButton(label: 'Derse başla', onPressed: () {}),
          ),
          const SizedBox(height: 10),
          BigButton(label: 'Başlat', icon: Ic.play, onPressed: () {}),
          const SizedBox(height: 10),
          SoftButton(label: 'Serbest çalışma', onPressed: () {}),
          const _Head('7', 'Nota renkleri (yalnız nota olarak)'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, n) in [
                'Do',
                'Re',
                'Mi',
                'Fa',
                'Sol',
                'La',
                'Si',
              ].indexed)
                NoteTile(label: n, index: i, size: 40),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Soru seçeneğinde ve soru klavyesinde kullanılmaz: '
            'renk cevabı ele verir.',
            style: TT.small,
          ),
        ],
      ),
    );
    final hold = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('held'))),
    );
    await shot(second, 'dil_2_kart_dugme_nota');
    await hold.up();
    await tester.pump(const Duration(milliseconds: 200));
  });
}
