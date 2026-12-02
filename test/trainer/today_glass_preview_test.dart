// DESIGN-47 preview for review, not a regression gate. Draws a "Bugün"
// screen in the soft-glass reference style (two-tone headline, mascot hero,
// arc tiles, floating nav with a glass orb) with the real palette and fonts:
//   flutter test test/trainer/today_glass_preview_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
// Every number on it is sample data; nothing here is wired to the app.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/tour_fonts.dart';

const _dir = String.fromEnvironment('TOUR_DIR');

class _Preview extends StatelessWidget {
  const _Preview({required this.boundary, required this.hero});
  final GlobalKey boundary;
  final ImageProvider hero;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: trainerTheme(),
    home: RepaintBoundary(
      key: boundary,
      child: Scaffold(
        backgroundColor: TC.canvas,
        body: Stack(
          children: [
            const Positioned.fill(child: _Haze()),
            SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                children: [
                  _Greeting(avatar: hero),
                  const SizedBox(height: 22),
                  const _Headline(),
                  const SizedBox(height: 22),
                  _NextCard(mascot: hero),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(child: Text('Kaldığın yerden', style: TT.h3)),
                      Text('Düzenle', style: TT.small),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ArcTile(
                          icon: Icons.local_fire_department_rounded,
                          color: TC.orange,
                          value: 5 / 7,
                          title: 'Seri',
                          caption: '5 gün',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ArcTile(
                          icon: Icons.flag_rounded,
                          color: TC.primary,
                          value: 3 / 5,
                          title: 'Bu hafta',
                          caption: '3 / 5 çalışma',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Positioned(left: 20, right: 20, bottom: 28, child: _Nav()),
          ],
        ),
      ),
    ),
  );
}

/// Soft blue and lilac light in the top corner, as in the reference.
class _Haze extends StatelessWidget {
  const _Haze();
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: -140,
        right: -120,
        child: _blob(420, TC.deckTints[1].withValues(alpha: 0.9)),
      ),
      Positioned(top: 40, right: -60, child: _blob(300, TC.primarySoft)),
      Positioned(top: 330, left: -160, child: _blob(360, TC.deckTints[2])),
    ],
  );

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.avatar});
  final ImageProvider avatar;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 48,
        height: 48,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [TC.primarySoft, TC.deckTints[1]]),
        ),
        child: ClipOval(
          child: Container(
            color: TC.card,
            child: Image(image: avatar, fit: BoxFit.cover),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Günaydın', style: TT.small),
            Text('Bugün 12 dk planın var', style: TT.title),
          ],
        ),
      ),
      _RoundButton(icon: Icons.calendar_month_rounded, dot: true),
    ],
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.dot = false});
  final IconData icon;
  final bool dot;
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: TC.card,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: TC.cardShadow,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, size: 21, color: TC.ink),
      ),
      if (dot)
        Positioned(
          top: 4,
          right: 4,
          child: Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: TC.primary,
              shape: BoxShape.circle,
              border: Border.all(color: TC.card, width: 1.5),
            ),
          ),
        ),
    ],
  );
}

class _Headline extends StatelessWidget {
  const _Headline();
  @override
  Widget build(BuildContext context) {
    final big = TT.h1.copyWith(fontSize: 36, height: 1.1, letterSpacing: -1.2);
    return Text.rich(
      TextSpan(
        style: big,
        children: [
          const TextSpan(text: 'Sesin bugün\n'),
          TextSpan(
            text: 'ısınmaya',
            style: big.copyWith(color: TC.primary),
          ),
          const TextSpan(text: ' hazır.'),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.mascot});
  final ImageProvider mascot;
  @override
  Widget build(BuildContext context) => Container(
    height: 236,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          TC.isDark ? TC.deckTints[1] : TC.card.withValues(alpha: 0.92),
          TC.deckTints[1],
          TC.deckTints[0],
        ],
        stops: const [0, 0.55, 1],
      ),
      border: Border.all(color: TC.isDark ? TC.line : TC.card, width: 1.2),
      boxShadow: [
        BoxShadow(
          color: TC.heroShadow,
          blurRadius: 30,
          offset: const Offset(0, 14),
        ),
      ],
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: -10,
          bottom: 22,
          width: 168,
          height: 168,
          child: Image(image: mascot, fit: BoxFit.contain),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: TC.card,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule_rounded, size: 14, color: TC.primary),
                    const SizedBox(width: 5),
                    Text(
                      'Sıradaki · 4 dk',
                      style: TT.small.copyWith(
                        color: TC.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('Nefes ve ısınma', style: TT.display.copyWith(fontSize: 24)),
              const SizedBox(height: 6),
              Text('Nefes · Mırıltı · Tek ses', style: TT.small),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    Container(
                      width: i == 0 ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        color: i == 0
                            ? TC.primary
                            : TC.primary.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  Text('3 adım', style: TT.small),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  _Pill(
                    label: 'Başlat',
                    icon: Icons.play_arrow_rounded,
                    filled: true,
                  ),
                  const SizedBox(width: 10),
                  const _Pill(label: 'Planı gör'),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.icon, this.filled = false});
  final String label;
  final IconData? icon;
  final bool filled;
  @override
  Widget build(BuildContext context) {
    final fg = filled ? TC.onSun : TC.ink;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: filled ? null : TC.card,
        gradient: filled
            ? LinearGradient(colors: [TC.sky, TC.primaryFill])
            : null,
        boxShadow: filled
            ? [
                BoxShadow(
                  color: TC.primary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: fg, size: 22),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TT.title.copyWith(
              color: fg,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcTile extends StatelessWidget {
  const _ArcTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.title,
    required this.caption,
  });
  final IconData icon;
  final Color color;
  final double value;
  final String title;
  final String caption;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: TC.cardShadow,
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      children: [
        SizedBox(
          width: 118,
          height: 64,
          child: CustomPaint(
            painter: _ArcPainter(value: value, color: color, track: TC.line),
            child: Align(
              alignment: const Alignment(0, 0.9),
              child: Icon(icon, color: color, size: 28),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(title, style: TT.h2),
        const SizedBox(height: 2),
        Text(caption, style: TT.small.copyWith(fontSize: 13)),
      ],
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.value, required this.color, required this.track});
  final double value;
  final Color color;
  final Color track;
  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final r = size.width / 2 - stroke / 2;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height),
      radius: r,
    );
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, p(track));
    canvas.drawArc(rect, math.pi, math.pi * value, false, p(color));
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.value != value;
}

/// Floating bar in the reference's shape: the selected tab is a labelled
/// pill, the others are round buttons; the glass orb sits beside it at the
/// same height. Tabs, icons and labels are the app's real three.
class _Nav extends StatelessWidget {
  const _Nav();
  static const _h = 68.0;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Container(
          height: _h,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: TC.navBar,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: TC.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: TC.isDark
                        ? TC.primary.withValues(alpha: 0.16)
                        : TC.navPill,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Ic.house, color: TC.primary, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Bugün',
                        style: TT.title.copyWith(
                          color: TC.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const _NavDot(icon: Ic.layoutGrid),
              const SizedBox(width: 6),
              const _NavDot(icon: Ic.chartNoAxesColumn),
            ],
          ),
        ),
      ),
      const SizedBox(width: 12),
      const _GlassOrb(size: _h),
    ],
  );
}

class _NavDot extends StatelessWidget {
  const _NavDot({required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: TC.canvas,
      border: Border.all(color: TC.line),
    ),
    child: Icon(icon, color: TC.muted, size: 22),
  );
}

/// Glass sphere for the "sing now" shortcut: a lilac-to-cyan rim, a deep
/// blue body lit from below, and a soft highlight at the top. In the app this
/// would be the existing AudioReactiveOrb in its idle phase.
class _GlassOrb extends StatelessWidget {
  const _GlassOrb({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(2.5),
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: SweepGradient(
        colors: [
          Color(0xFFB9A4F5),
          Color(0xFF7FD8FF),
          Color(0xFF3D6FE0),
          Color(0xFFB9A4F5),
        ],
      ),
    ),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(0.1, 0.55),
          radius: 0.95,
          colors: [Color(0xFF8CEBFF), Color(0xFF3B7BE8), Color(0xFF1E2F86)],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top highlight: a white ellipse fading downward.
          Align(
            alignment: const Alignment(0, -0.78),
            child: Container(
              width: size * 0.56,
              height: size * 0.3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.elliptical(size * 0.28, size * 0.15),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.55),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Icon(Ic.mic, color: Colors.white, size: size * 0.36),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('today glass preview', skip: _dir.isEmpty, (tester) async {
    await tester.runAsync(loadTourFonts);
    final view = tester.view;
    view.physicalSize = const Size(1179, 2556);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    addTearDown(() => TC.use(TrainerBrightness.light));

    final hero = MemoryImage(
      File('assets/mascot/launch_hello.png').readAsBytesSync(),
    );

    for (final mode in TrainerBrightness.values) {
      TC.use(mode);
      final boundary = GlobalKey();
      await tester.pumpWidget(_Preview(boundary: boundary, hero: hero));
      await tester.runAsync(
        () => precacheImage(hero, tester.element(find.byType(Scaffold))),
      );
      await tester.pump();
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 3);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$_dir/today_glass_${mode.name}.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  });
}
