import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/trainer_audio.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../ui/note_scene.dart';

/// What the page's stage hears: which sound was asked for, and when it
/// really started. It only follows [TrainerAudio]; it times and scores
/// nothing.
class StageSound extends ChangeNotifier {
  StageSound(this.audio) {
    audio.playing.addListener(_ended);
  }
  final TrainerAudio audio;

  Object? _tag;
  SoundSpec? _spec;
  int _asked = 0, _starts = 0;
  bool _started = false, _closed = false;

  /// The caller's name for the sound playing now; null in silence.
  Object? get tag => _tag;

  /// The sound itself, while it plays.
  SoundSpec? get spec => _spec;

  /// Changes with every sound that reaches the speaker; null before that
  /// and in silence.
  int? get started => _started ? _starts : null;

  void play(SoundSpec spec, Object tag, {VoidCallback? onPresented}) {
    final asked = ++_asked;
    _tag = tag;
    _spec = spec;
    _started = false;
    unawaited(
      audio.play(
        spec,
        onStarted: () {
          if (_closed || asked != _asked) return;
          _starts++;
          _started = true;
          notifyListeners();
        },
        onPresented: onPresented,
      ),
    );
    notifyListeners();
  }

  void _ended() {
    if (_closed || audio.playing.value || _tag == null) return;
    _asked++;
    _tag = null;
    _spec = null;
    _started = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    audio.playing.removeListener(_ended);
    super.dispose();
  }
}

/// One item of a trainer as lanterns (TEMA-01).
///
/// While [shown] is null the answer is still open: how many notes a scale,
/// a chord or a progression has is part of the answer, so each waits as one
/// closed lantern. An interval is two notes whatever it is.
class SoundScene extends StatelessWidget {
  const SoundScene({
    super.key,
    required this.kind,
    required this.spec,
    required this.shown,
    this.sound,
    this.mood = NoteMood.waiting,
    this.ladder = const [],
    this.nameOf,
    this.span,
  });
  final TrainerKind kind;
  final SoundSpec spec;

  /// The item to draw at its pitch; null keeps the lanterns closed.
  final String? shown;

  /// [StageSound.started] while [spec] itself sounds.
  final int? sound;
  final NoteMood mood;

  /// Single notes only: every note on offer, drawn low to high with the
  /// sounding one among them.
  final Iterable<String> ladder;
  final String Function(String)? nameOf;

  /// Intervals only: the widest one on offer, in half steps, so a small one
  /// stays smaller than a large one. Null: this one fills the height.
  final int? span;

  /// The words under the lanterns need a taller band.
  double get _band => switch (kind) {
    TrainerKind.pitch || TrainerKind.progression => 26,
    _ => 12,
  };

  @override
  Widget build(BuildContext context) {
    final events = spec.events;
    final item = shown;
    if (item == null) {
      return NoteScene(
        object: NoteObject.lantern,
        count: kind == TrainerKind.interval ? 2 : 1,
        sound: sound,
        onsets: switch (kind) {
          TrainerKind.interval => [
            for (final e in events.take(2)) e.startSeconds,
          ],
          // After a cadence or a reference note: the last one is asked.
          TrainerKind.pitch => [events.last.startSeconds],
          _ => const [0],
        },
        bandHeight: _band,
      );
    }
    return switch (kind) {
      TrainerKind.pitch => _rungs(item, events.last.startSeconds),
      TrainerKind.interval => _interval(events),
      TrainerKind.chord => _chord(events),
      TrainerKind.scale => _open(
        notes: [for (final e in events) e.midiNotes.first],
        onsets: [for (final e in events) e.startSeconds],
      ),
      TrainerKind.progression => _open(
        // By the bass, the note a progression is followed by.
        notes: [for (final e in events) e.midiNotes.reduce(math.min)],
        onsets: [for (final e in events) e.startSeconds],
        names: Progressions.byId(item).label.split('-'),
      ),
    };
  }

  Widget _open({
    required List<int> notes,
    required List<double?> onsets,
    double? together,
    List<String> names = const [],
    int dots = 0,
    int span = 0,
  }) {
    final low = notes.reduce(math.min), own = notes.reduce(math.max) - low;
    final full = math.max(own, span);
    return NoteScene(
      object: NoteObject.lantern,
      count: notes.length,
      heights: [
        for (final n in notes) full == 0 ? 0 : (2 * (n - low) - own) / full,
      ],
      onsets: onsets,
      together: together,
      sound: sound,
      mood: mood,
      names: names,
      dots: dots,
      bandHeight: _band,
    );
  }

  Widget _interval(List<ToneEvent> events) {
    final notes = [for (final e in events.take(2)) e.midiNotes.first];
    return _open(
      notes: notes,
      onsets: [for (final e in events.take(2)) e.startSeconds],
      // A lesson plays both notes at once after their own turns.
      together: events.length > 2 ? events[2].startSeconds : null,
      dots: math.max(0, (notes[1] - notes[0]).abs() - 1),
      span: span ?? 0,
    );
  }

  Widget _chord(List<ToneEvent> events) {
    final notes = events.last.midiNotes;
    final broken = events.length > 1;
    return _open(
      notes: notes,
      onsets: [
        for (var i = 0; i < notes.length; i++)
          broken ? events[i].startSeconds : 0,
      ],
      together: broken ? events.last.startSeconds : null,
    );
  }

  /// Every note on offer, low to high, the sounding one lit and named.
  Widget _rungs(String item, double onset) {
    final rungs = {...ladder, item}.toList()
      ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
    final at = rungs.indexOf(item), n = rungs.length;
    return NoteScene(
      object: NoteObject.lantern,
      count: 1,
      heights: [for (final r in rungs) n == 1 ? 0 : int.parse(r) / 11 * 2 - 1],
      // A long row has room for the asked name only.
      names: [
        for (final (i, r) in rungs.indexed)
          n <= 8 || i == at ? nameOf?.call(r) ?? '' : '',
      ],
      focus: at,
      onsets: [for (var i = 0; i < n; i++) i == at ? onset : null],
      sound: sound,
      mood: mood,
      bandHeight: _band,
    );
  }
}
