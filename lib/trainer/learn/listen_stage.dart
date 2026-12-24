import 'dart:math';

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart';
import '../../domain/lang.dart';
import '../../features/rhythm_imitation/jelly_scene.dart';
import '../ui/exercise_page.dart';
import '../ui/note_scene.dart';

enum _View { pair, tune, single, ladder, metre }

/// What the stage of a "listen, then pick" item shows (TEMA-01).
///
/// Everything here is fixed by the level or the kind of question, never by
/// the item, so the stage cannot tell the answer: a scale waits as one
/// lantern because scales differ in how many notes they have, and metre as
/// one closed jelly because the beats are the answer.
class ListenStage {
  /// Two notes, or a tune of [notes]: which way it goes.
  const ListenStage.direction({
    this.notes = 2,
    this.span,
    this.halfSteps = false,
    this.line,
  }) : tone = StageTone.direction,
       _view = notes == 2 ? _View.pair : _View.tune,
       caps = null,
       icons = !halfSteps;

  /// Two notes: how far apart. [span] is the widest answer in half steps.
  const ListenStage.interval({required double this.span, this.line, this.caps})
    : tone = StageTone.distance,
      _view = _View.pair,
      notes = 2,
      halfSteps = true,
      icons = false;

  const ListenStage.scale({this.line, this.caps})
    : tone = StageTone.distance,
      _view = _View.single,
      notes = 1,
      span = null,
      halfSteps = false,
      icons = false;

  const ListenStage.degree({this.line, this.caps})
    : tone = StageTone.distance,
      _view = _View.ladder,
      notes = 1,
      span = null,
      halfSteps = false,
      icons = false;

  const ListenStage.metre({this.line})
    : tone = StageTone.rhythm,
      _view = _View.metre,
      caps = null,
      notes = 1,
      span = null,
      halfSteps = false,
      icons = false;

  final StageTone tone;
  final _View _view;

  /// Objects waiting before the answer.
  final int notes;

  /// Half steps drawn over the scene's full height, so one step stays
  /// smaller than two; null = the item's own span fills it.
  final double? span;

  /// The distance is counted out after the answer.
  final bool halfSteps;

  /// Small words over the question, and a line under it.
  final String? caps, line;

  /// The answers' icons mean something here (up, down).
  final bool icons;

  /// After the answer: what the item was, in one line.
  String? explain(ListenChoiceRound round, int item) {
    if (round is MeterListenChoiceRound) {
      final beats = round.round.items[item].$1.beats;
      return tr(
        'Tiz tık her $beats vuruşta bir geldi.',
        'The higher click came every $beats beats.',
      );
    }
    if (!halfSteps) return null;
    final [a, b] = round.notesOf(item);
    final steps = _semitones(a, b).abs().round();
    return steps == 1
        ? tr('Aradaki mesafe: 1 yarım ses.', 'One half step apart.')
        : tr('Aradaki mesafe: $steps yarım ses.', '$steps half steps apart.');
  }
}

double _semitones(double from, double to) => 12 * log(to / from) / ln2;

/// Draws [stage] for one item. Until [answered] it reads nothing of the
/// item but when its notes start; pitches come in only with the answer.
class ListenStageScene extends StatelessWidget {
  const ListenStageScene({
    super.key,
    required this.stage,
    required this.round,
    required this.item,
    required this.options,
    required this.answered,
    required this.chosen,
    required this.sounding,
    required this.soundsStarted,
  });
  final ListenStage stage;
  final ListenChoiceRound round;
  final int item;

  /// The answers in words, for the names under a ladder.
  final List<String> options;
  final bool answered;
  final int? chosen;
  final ListenSound? sounding;
  final int soundsStarted;

  /// An example is not the item: it lights nothing.
  bool get _sounds => sounding != null && sounding != ListenSound.example;

  @override
  Widget build(BuildContext context) {
    final correct = round.correctOf(item);
    final other = answered && sounding == ListenSound.chosen && chosen != null;
    final shown = other ? chosen! : correct;
    if (stage._view == _View.metre) return _metre(shown);

    final object = stage.tone == StageTone.direction
        ? NoteObject.balloon
        : NoteObject.lantern;
    final sound = _sounds ? soundsStarted : null;
    final onsets = round.onsetsAs(item, shown);
    final band = stage._view == _View.ladder ? 26.0 : 12.0;
    if (!answered) {
      return NoteScene(
        object: object,
        count: stage.notes,
        sound: sound,
        onsets: switch (stage._view) {
          _View.single => const [0],
          _View.ladder => [onsets.last],
          _ => onsets,
        },
        bandHeight: band,
      );
    }
    final mood = other
        ? NoteMood.chosen
        : chosen == correct
        ? NoteMood.right
        : NoteMood.played;
    if (stage._view == _View.ladder) {
      // Every degree on offer, low to high, over the key's first note.
      final rungs = [
        for (var o = 0; o < options.length; o++)
          (
            o,
            () {
              final [tonic, target] = round.notesAs(item, o);
              return _semitones(tonic, target);
            }(),
          ),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      final at = rungs.indexWhere((r) => r.$1 == shown);
      return NoteScene(
        object: object,
        count: stage.notes,
        heights: [for (final (_, s) in rungs) (s / 6 - 1).clamp(-1.0, 1.0)],
        names: [for (final (o, _) in rungs) options[o].split(' ').first],
        focus: at,
        sound: sound,
        onsets: [
          for (var i = 0; i < rungs.length; i++) i == at ? onsets.last : null,
        ],
        mood: mood,
        bandHeight: band,
      );
    }
    final notes = round.notesAs(item, shown);
    final low = notes.reduce(min), high = notes.reduce(max);
    final own = _semitones(low, high);
    final full = max(own, stage.span ?? 0);
    return NoteScene(
      object: object,
      count: stage.notes,
      heights: [
        for (final n in notes)
          full == 0 ? 0 : (2 * _semitones(low, n) - own) / full,
      ],
      sound: sound,
      onsets: onsets,
      mood: mood,
      dots: stage.halfSteps ? own.round() - 1 : 0,
      bandHeight: band,
    );
  }

  Widget _metre(int shown) {
    final beats = (round as MeterListenChoiceRound).beatsOf(shown);
    final onsets = [
      for (final s in round.onsetsAs(item, shown)) (s * 1000).round(),
    ];
    return ExcludeSemantics(
      child: JellyScene(
        onsetsMs: onsets,
        lastBeatMs: (onsets[1] - onsets[0]).toDouble(),
        mode: _sounds
            ? JellyMode.listening
            : answered
            ? JellyMode.finished
            : JellyMode.idle,
        started: _sounds,
        hidden: !answered,
        counts: answered
            ? [for (var i = 0; i < onsets.length; i++) i % beats + 1]
            : const [],
        bandHeight: 36,
      ),
    );
  }
}
