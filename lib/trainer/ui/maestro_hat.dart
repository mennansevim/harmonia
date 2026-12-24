import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../state/trainer_store.dart';
import '../../app/ui/stage_tone.dart';
import 'kit.dart';

/// A one-shot curtain call. The brim is a record, the plume a pair of notes.
class MaestroReveal extends StatefulWidget {
  const MaestroReveal({super.key, required this.verdict, this.verdictKey});

  final String verdict;
  final Key? verdictKey;

  @override
  State<MaestroReveal> createState() => _MaestroRevealState();
}

class _MaestroRevealState extends State<MaestroReveal>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _voice = MethodChannel('vocalart/maestro_voice');
  bool _announced = false;

  Future<void> _voiceCommand(
    String command, [
    Map<String, String>? args,
  ]) async {
    try {
      await _voice.invokeMethod<void>(command, args);
    } on MissingPluginException {
      // Only the two mobile hosts have a voice.
    } on PlatformException {
      // System speech may be unavailable. The visible verdict is independent.
    }
  }

  void _announce() {
    if (_announced || _beat.value < .5) return;
    final scope = TrainerScope.maybeRead(context);
    if (scope == null ||
        !scope.store.uiSounds ||
        scope.audio.playing.value ||
        ModalRoute.of(context)?.isCurrent == false ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _announced = true;
    unawaited(
      _voiceCommand('announce', {
        'text': widget.verdict,
        'language': Lang.en ? 'en-US' : 'tr-TR',
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _beat.addListener(_announce);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _announced) {
      unawaited(_voiceCommand('stop'));
    }
  }

  late final _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ResoniaMotion.reduced(context)) {
      _beat.value = 1;
    } else if (_beat.isDismissed) {
      _beat.forward();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_announced) unawaited(_voiceCommand('stop'));
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      color: StageTheme.maybeOf(context)?.field,
      gradient: StageTheme.maybeOf(context) != null
          ? null
          : const RadialGradient(
              center: Alignment(0, -.48),
              radius: 1.05,
              colors: [Color(0xff365783), Color(0xff14274b), Color(0xff101d38)],
            ),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 152,
            child: RepaintBoundary(
              child: CustomPaint(painter: _HatPainter(_beat)),
            ),
          ),
          Text(
            tr('MAESTRO ŞAPKA', 'MAESTRO HAT'),
            style: TT.caps.copyWith(
              fontFamily: 'Manrope',
              // Gold reads on the navy card, not on every stage colour.
              color: StageTheme.maybeOf(context) != null
                  ? Colors.white
                  : const Color(0xffffd993),
            ),
          ),
          const SizedBox(height: 4),
          FadeTransition(
            opacity: _beat.drive(CurveTween(curve: const Interval(.48, .73))),
            child: Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                widget.verdict,
                key: widget.verdictKey,
                textAlign: TextAlign.center,
                style: TT.h1.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HatPainter extends CustomPainter {
  _HatPainter(this.beat) : super(repaint: beat);
  final Animation<double> beat;
  static const _gold = Color(0xffffd281);
  static const _ice = Color(0xffb6edff);
  static const _navy = Color(0xff102446);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 270, size.height / 152);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    final t = beat.value;
    final sway = math.sin(t * math.pi * 4) * (1 - t);
    final accent = math.sin(math.pi * const Interval(.48, .92).transform(t));
    final ink = Paint()..isAntiAlias = true;
    void fill(Path shape, Color color) =>
        canvas.drawPath(shape, ink..color = color);
    void stroke(Path shape, Color color, double width) => canvas.drawPath(
      shape,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          ink..color = color,
        );
    void note(double x, double y, double s, double angle, Color color) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.scale(s);
      oval(-3, 0, 10, 7, color);
      stroke(
        Path()
          ..moveTo(1, 0)
          ..lineTo(1, -18)
          ..quadraticBezierTo(10, -15, 8, -9),
        color,
        2.6,
      );
      canvas.restore();
    }

    oval(0, 61, 104 - 8 * accent, 7, const Color(0x600b1730));
    for (final side in [-1, 1]) {
      note(
        side * (87.0 + accent * 14),
        -9 - side * 10 - accent * 18,
        .8 + .2 * accent,
        side * .23,
        side == 1 ? _gold : _ice,
      );
      final x = side * 104.0, y = side * 20.0;
      fill(
        Path()
          ..moveTo(x, y - 5)
          ..quadraticBezierTo(x, y, x + 4, y)
          ..quadraticBezierTo(x, y, x, y + 5)
          ..quadraticBezierTo(x, y, x - 4, y)
          ..quadraticBezierTo(x, y, x, y - 5),
        _ice,
      );
    }

    canvas.save();
    canvas.translate(0, 3 - 7 * accent);
    canvas.rotate(sway * .16 - .045);
    final brim = Rect.fromCenter(
      center: const Offset(0, 36),
      width: 156,
      height: 32,
    );
    canvas.drawOval(brim.shift(const Offset(0, 4)), ink..color = _navy);
    canvas.drawOval(brim, ink..color = const Color(0xff395a86));
    for (final inset in [3.0, 10.0, 17.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: brim.center,
          width: brim.width - inset * 2,
          height: brim.height - inset * .32,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xff86b8cf),
      );
    }

    final crown = Path()
      ..moveTo(-54, 31)
      ..cubicTo(-47, 1, -41, -17, -21, -28)
      ..cubicTo(-7, -35, 8, -37, 16, -51)
      ..quadraticBezierTo(20, -57, 25, -51)
      ..cubicTo(37, -37, 27, -31, 37, -18)
      ..quadraticBezierTo(52, -1, 54, 31)
      ..quadraticBezierTo(4, 49, -54, 31)
      ..close();
    canvas.drawPath(
      crown,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffa9e5e8), Color(0xff4faab9), Color(0xff295678)],
        ).createShader(crown.getBounds()),
    );
    stroke(crown, _navy, 2);
    stroke(
      Path()
        ..moveTo(-41, 6)
        ..quadraticBezierTo(-32, -18, -12, -24)
        ..quadraticBezierTo(10, -31, 17, -42),
      const Color(0xffb9f0e8),
      2,
    );
    // Brass note pin and narrow ribbon around the crown.
    final ribbon = Path()
      ..moveTo(-54, 22)
      ..quadraticBezierTo(-2, 37, 53, 20)
      ..lineTo(55, 32)
      ..quadraticBezierTo(0, 50, -55, 33)
      ..close();
    fill(ribbon, _navy);
    stroke(
      Path()
        ..moveTo(-53, 24)
        ..quadraticBezierTo(-2, 39, 53, 22),
      _gold,
      1.8,
    );
    note(37, 26, .64, -.12, _gold);
    note(22, -43, .95, .28, _gold);
    note(30, -44, .63, .44, _ice);

    final blink =
        1 -
        .91 *
            math.pow(
              math.sin(math.pi * const Interval(.33, .45).transform(t)),
              2,
            );
    for (final x in [-16.0, 13.0]) {
      oval(x, 3, 6, 9 * blink, _navy);
      if (blink > .7) oval(x + .8, 1, 1.7, 2, Colors.white);
    }
    final mouth = 3 + 5 * accent * math.sin(t * math.pi * 9).abs();
    fill(
      Path()
        ..moveTo(-8, 13)
        ..quadraticBezierTo(0, 16, 8, 12)
        ..quadraticBezierTo(1, 19 + mouth, -8, 13),
      _navy,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HatPainter oldDelegate) => beat != oldDelegate.beat;
}

/// All-time listening evidence and the saved range use independent sources.
class MaestroProfile extends StatelessWidget {
  const MaestroProfile({super.key, required this.store});
  final TrainerStore store;

  String? get _range {
    final pair = store.koroRange?.split('-').map(int.tryParse).toList();
    if (pair case [
      final int low,
      final int high,
    ] when low >= 0 && high <= 127 && high >= low) {
      return '${PitchClass.midiName(low, store.notation)} – ${PitchClass.midiName(high, store.notation)}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final measured = store.progressInsight.measured;
    final notes = measured
        .where((e) => e.kind == TrainerKind.pitch)
        .firstOrNull;
    String score(int correct, int answers) => tr(
      'İlk denemede $answers soruda $correct doğru',
      '$correct of $answers correct on the first try',
    );
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TT.title),
          Text(value, style: TT.small),
        ],
      ),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Müzik profilin', 'Your music profile'), style: TT.h2),
          row(
            tr('Nota tanıma', 'Note recognition'),
            notes == null
                ? tr('Henüz yeterli yanıt yok', 'More answers needed')
                : score(notes.correct, notes.answers),
          ),
          for (final e in measured.where((e) => e.kind != TrainerKind.pitch))
            row(e.kind.title, score(e.correct, e.answers)),
          row(
            tr(
              'Ses aralığı · deneysel test',
              'Vocal range · experimental test',
            ),
            _range ?? tr('Henüz ölçülmedi', 'Not measured yet'),
          ),
        ],
      ),
    );
  }
}
