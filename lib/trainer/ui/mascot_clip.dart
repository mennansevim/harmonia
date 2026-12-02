import '../../app/theme/resonia_theme.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'mascot_characters.dart';

/// The AI-made mascot clips: transparent animated WebPs under
/// `assets/mascot/anim/`, played once. All are made with Masko from the
/// approved character (LoveBird); nothing here redraws or alters it.
enum MascotClip {
  /// A clear, measured miss: a small sympathetic wince, then a kind nod and
  /// a "once more" wing. Never mocking.
  offPitch('assets/mascot/anim/01_off_pitch.webp'),

  /// A measured correct answer: one wing up in a proud "great job", a small
  /// nod. Only after a valid match.
  goodPitch('assets/mascot/anim/02_good_pitch.webp'),

  /// Your turn: a little hop, one wing raised out to the side to hand the
  /// stage to the learner (two wings, microphone on the headset).
  yourTurn('assets/mascot/anim/03_your_turn.webp'),

  /// The reference is playing: wings on the earcups, eyes closed, the bird
  /// listens with the learner. Never shown while the microphone records.
  listen('assets/mascot/anim/04_listen.webp'),

  /// First greeting: the bird waves one wing hello with a small bounce;
  /// two wings, microphone on the headset.
  hello('assets/mascot/anim/05_hello.webp'),

  /// A finished, measured result: a jump of joy, wings up.
  celebrate('assets/mascot/anim/07_celebrate.webp');

  // There is no clap clip: ClapBird (clap_bird.dart) swings the wings of
  // the layered pose in assets/mascot/clap/ on a rhythm.

  const MascotClip(this.asset);
  final String asset;
}

/// Clip bytes and decoded first frames, kept for the app's lifetime, so a
/// clip that starts again shows its first frame at once instead of an empty
/// box while the file decodes. Each clip is a 320 px canvas from
/// `tool/mascot_clips.sh`: about 0.3-0.6 MB of file bytes and 0.4 MB of
/// first-frame pixels.
abstract final class _ClipCache {
  // Keyed by asset path: each character has its own files.
  static final _bytes = <String, Future<Uint8List>>{};
  static final _first = <String, ui.FrameInfo>{};
  static final _loading = <String, Future<ui.FrameInfo?>>{};

  static Future<Uint8List> bytes(String clip) => _bytes[clip] ??= rootBundle
      .load(clip)
      .then((d) => d.buffer.asUint8List());

  /// The first frame if it is already decoded, else null.
  static ui.FrameInfo? firstNow(String clip) => _first[clip];

  static Future<ui.FrameInfo?> first(String clip) =>
      _loading[clip] ??= () async {
        try {
          final codec = await ui.instantiateImageCodec(await bytes(clip));
          final frame = await codec.getNextFrame();
          codec.dispose();
          return _first[clip] = frame;
        } catch (_) {
          // Let a later attempt try again.
          _loading.remove(clip);
          _bytes.remove(clip);
          return null;
        }
      }();
}

/// Plays a [MascotClip] once and holds its last frame. Frames are decoded
/// one ahead rather than all at once, so memory stays at about two frames
/// plus the cached first frame. With reduced motion it shows the first frame
/// still; if the asset fails to load it shows an empty box. Display only.
class MascotClipView extends StatefulWidget {
  const MascotClipView({
    super.key,
    required this.clip,
    this.size = 96,
    this.placeholder,
    this.character = MascotCharacter.standard,
  });

  final MascotClip clip;

  /// Whose clip. The default bird unless given; the launch splash always
  /// plays the brand bird. A character without this clip shows
  /// [placeholder] (callers check [MascotCharacter.clip] first).
  final MascotCharacter character;
  final double size;

  /// Shown until the clip's first frame is decoded, so a screen that must
  /// not blink (the launch splash) keeps a still of the same frame there.
  final Widget? placeholder;

  /// Decodes every clip's first frame ahead of time. A screen that will
  /// show clips calls this when it opens, so the first clip appears at once.
  static Future<void> warmUp([
    MascotCharacter character = MascotCharacter.standard,
  ]) => Future.wait([
    for (final c in MascotClip.values)
      if (character.clip(c) case final asset?) _ClipCache.first(asset),
  ]);

  @override
  State<MascotClipView> createState() => _MascotClipViewState();
}

class _MascotClipViewState extends State<MascotClipView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  ui.Codec? _codec;
  ui.Image? _image;
  ui.FrameInfo? _next;
  Duration _end = Duration.zero;
  int _index = 0;
  bool _reduce = false;
  bool _disposed = false;

  String? get _asset => widget.character.clip(widget.clip);

  @override
  void initState() {
    super.initState();
    _ticker; // Create now so dispose() never builds it.
    final asset = _asset;
    // Already decoded: show it in the very first build, no empty frame.
    final cached = asset == null ? null : _ClipCache.firstNow(asset);
    if (cached != null) {
      _image = cached.image.clone();
      _end = cached.duration;
    }
  }

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = ResoniaMotion.reduced(context);
    // Load only now: [_reduce] must be known before deciding to animate
    // (with a cached first frame, _load() used to run before it was set and
    // the clip played under Reduce Motion).
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final asset = _asset;
    if (asset == null) return; // This character has no such clip.
    try {
      if (_image == null) {
        final first = await _ClipCache.first(asset);
        if (_disposed || first == null) return;
        setState(() {
          _image = first.image.clone();
          _end = first.duration;
        });
      }
      if (_reduce) return;
      final codec = await ui.instantiateImageCodec(
        await _ClipCache.bytes(asset),
      );
      if (_disposed) {
        codec.dispose();
        return;
      }
      _codec = codec;
      if (codec.frameCount <= 1) return;
      // The first frame is already on screen; skip the codec's copy.
      final skipped = await codec.getNextFrame();
      skipped.image.dispose();
      if (_disposed) return;
      _prefetch();
      _ticker.start();
    } catch (_) {
      // Missing or undecodable clip: the screen simply has no mascot.
    }
  }

  void _prefetch() {
    final codec = _codec;
    if (codec == null || _index + 1 >= codec.frameCount) return;
    codec.getNextFrame().then((f) {
      if (_disposed) {
        f.image.dispose();
      } else {
        _next = f;
      }
    });
  }

  void _tick(Duration elapsed) {
    final next = _next;
    if (next == null || elapsed < _end) return;
    final old = _image;
    _next = null;
    _index++;
    _end += next.duration;
    setState(() => _image = next.image);
    old?.dispose();
    if (_index + 1 >= _codec!.frameCount) {
      _ticker.stop(); // Hold the last frame.
    } else {
      _prefetch();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker.dispose();
    _next?.image.dispose();
    _image?.dispose();
    _codec?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: widget.size,
      child: _image == null
          ? widget.placeholder
          : RawImage(
              image: _image,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.medium,
            ),
    ),
  );
}
