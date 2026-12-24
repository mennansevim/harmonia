import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/perception/melodic_dictation.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../learn/dictation_board.dart';
import '../quiz/quiz_view.dart' show PianoAnswer;
import '../ui/exercise_header.dart';
import '../ui/jelly_stage.dart' show compactStage;
import 'dictation_level.dart';

export 'rhythm_dictation_screen.dart';

// Melodic dictation (B2); the rhythmic one (B3) is in
// rhythm_dictation_screen.dart. Tap-based listening practice:
// nothing here uses the microphone, writes XP, mastery or history, or
// becomes a score. A ladder step is saved locally, like the echo ladders.

/// Melody lengths of the melodic dictation ladder, one per level.
const melodicDictationLengths = [3, 4, 5, 6, 7];

/// Store key of the melodic dictation level (0-based).
const melodicDictationKey = 'dictation_melodic_level';

/// MIDI of the dictation tonic (Do4); every melody stays in Do4–Si4 so a
/// one-octave keyboard names each note exactly once.
const dictationTonic = 60;

/// A diatonic melody of [length] pitch classes in Do major inside one
/// octave. It starts on Do (said on screen) and moves by one to three
/// scale steps, never repeating a note straight away.
List<int> dictationMelody(math.Random random, int length) {
  const major = [0, 2, 4, 5, 7, 9, 11];
  var degree = 0;
  final out = [major[degree]];
  while (out.length < length) {
    final options = [
      for (final step in const [-3, -2, -1, 1, 2, 3])
        if (degree + step >= 0 && degree + step < major.length) degree + step,
    ];
    degree = options[random.nextInt(options.length)];
    out.add(major[degree]);
  }
  return out;
}

/// The melody as sound: 0.55 s notes, 0.7 s apart.
SoundSpec dictationSound(List<int> pitchClasses) => SoundSpec([
  for (var i = 0; i < pitchClasses.length; i++)
    ToneEvent(i * 0.7, 0.55, [dictationTonic + pitchClasses[i]]),
]);

/// Per-slot match of [answer] against [target], aligned by longest common
/// subsequence (K6): a skipped note no longer marks every later note
/// wrong. Missing slots are false. Display only.
List<bool> dictationMarks(List<int> answer, List<int> target) => [
  for (final s in alignDictation(answer, target).slots)
    s.mark == DictationMark.right,
];

/// Hear a short melody starting on Do, then tap its notes in order.
class MelodicDictationScreen extends StatefulWidget {
  const MelodicDictationScreen({super.key, this.random, this.player});
  final math.Random? random;
  final ReferenceClipPlayer? player;

  @override
  State<MelodicDictationScreen> createState() => _MelodicDictationState();
}

class _MelodicDictationState extends State<MelodicDictationScreen>
    with WidgetsBindingObserver {
  late final math.Random _random = widget.random ?? math.Random();
  int _level = 0;
  List<int> _melody = const [];
  final List<int> _answer = [];
  DictationAlignment? _marks;
  bool _ready = false;
  ReferenceClipPlayer? _player;
  bool _heard = false;
  bool _listening = false;

  /// The clip is really running, not only asked for (display only).
  bool _sounding = false;

  /// After checking: which of the two melodies was asked for.
  CompareSide? _comparing;
  bool _listenFailed = false;
  bool _active = true;
  int _playRevision = 0;

  bool get _requiresListening =>
      TrainerScope.read(context).liveAudio || widget.player != null;
  bool get _canAnswer => !_listening && (!_requiresListening || _heard);

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active || !_listening) return;
    ++_playRevision;
    setState(() {
      _listening = _sounding = false;
      _comparing = null;
      _listenFailed = true;
    });
    _player?.stop().ignore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _player?.close().ignore();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _level = _levelOf(TrainerScope.read(context));
    _newMelody();
  }

  int _levelOf(TrainerScope scope) => storedDictationLevel(
    scope,
    melodicDictationKey,
    melodicDictationLengths.length,
  );

  void _newMelody() {
    _melody = dictationMelody(_random, melodicDictationLengths[_level]);
    _answer.clear();
    _marks = null;
    _heard = false;
    _listenFailed = false;
  }

  void _play() => unawaited(_listen());

  /// Once checked, plays the learner's melody or the right one; tapping the
  /// other switches to it.
  void _compare(CompareSide side) {
    if (_listening) {
      if (_comparing == null) return;
      _cut();
    }
    unawaited(_listen(side));
  }

  /// Ends whatever sounds; its late end no longer counts as a listen.
  void _cut() {
    if (!_listening) return;
    ++_playRevision;
    _listening = _sounding = false;
    _comparing = null;
    _player?.stop().ignore();
  }

  Future<void> _listen([CompareSide? side]) async {
    if (!_requiresListening || !_active || _listening) return;
    final audio = TrainerScope.read(context).audio;
    final revision = ++_playRevision;
    final notes = side == CompareSide.chosen ? List.of(_answer) : _melody;
    setState(() {
      _listening = true;
      _comparing = side;
      _listenFailed = false;
    });
    bool current() => mounted && revision == _playRevision;
    var completed = false;
    try {
      final wav = await audio.render(dictationSound(notes));
      if (!current()) return;
      final player = _player ??=
          widget.player ?? JustAudioClipPlayer(requireNaturalCompletion: true);
      final handle = await player.playWav(wav.encode());
      if (current()) setState(() => _sounding = true);
      await handle.completed;
      completed = true;
    } catch (_) {
      if (current()) _player?.stop().ignore();
    } finally {
      if (current()) {
        setState(() {
          _listening = _sounding = false;
          _comparing = null;
          _listenFailed = !completed;
          if (completed) _heard = true;
        });
      }
    }
  }

  void _tap(int pc) {
    if (!_canAnswer || _marks != null || _answer.length >= _melody.length) {
      return;
    }
    setState(() => _answer.add(pc));
    unawaited(
      TrainerScope.read(
        context,
      ).audio.playNote(dictationTonic + pc, seconds: 0.5),
    );
  }

  void _check() {
    if (!_canAnswer || _answer.length != _melody.length) return;
    final marks = alignDictation(_answer, _melody);
    setState(() => _marks = marks);
    if (marks.right == _melody.length &&
        _level + 1 < melodicDictationLengths.length) {
      saveDictationLevel(
        TrainerScope.read(context),
        melodicDictationKey,
        _level + 1,
      );
    }
  }

  void _next() {
    _cut();
    setState(() {
      _level = _levelOf(TrainerScope.read(context));
      _newMelody();
    });
    _play();
  }

  void _retry() => setState(() {
    _cut();
    _answer.clear();
    _marks = null;
  });

  /// A bead: its note; once checked the right one, then yours if different.
  void _hear(int i) {
    final slot = _marks?.slots[i];
    final notes = slot == null ? [_answer[i]] : [slot.target, ?slot.given];
    unawaited(
      TrainerScope.read(context).audio.play(
        SoundSpec([
          for (final (k, pc) in notes.indexed)
            ToneEvent(k * 0.6, 0.5, [dictationTonic + pc]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notation = TrainerScope.of(context).store.notation;
    final levels = melodicDictationLengths.length;
    final marks = _marks;
    final allRight = marks?.right == _melody.length;
    final tonic = PitchClass.name(0, notation);
    return DictationBoard(
      header: ExerciseHeader(
        title: tr('Ezgi diktesi', 'Melodic dictation'),
        category: tr('Kulak eğitimi, ezgi', 'Ear training, melody'),
        progress: (_level + (allRight ? 1 : 0)) / levels,
        onInfo: () => showExerciseInfoSheet(
          context,
          title: tr('Bu egzersiz hakkında', 'About this exercise'),
          paragraphs: [
            tr(
              'Ezgiyi dinle; $tonic ile başlar. Notaları sırayla klavyeden seç.',
              'Listen; it starts on $tonic. Tap its notes in order.',
            ),
            tr(
              'Bütün notaları doğru yazınca bir üst seviye açılır.',
              'Writing every note right opens the next level.',
            ),
            tr(
              'Taslak: eğitimci onayı bekliyor. Dokunmalı pratiktir, sonucu puan ya da not sayılmaz.',
              'Draft: awaiting an educator. Tap practice; the result is not a score or a mark.',
            ),
          ],
        ),
        chips: [
          ExerciseChip(
            tr('Seviye ${_level + 1}/$levels', 'Level ${_level + 1}/$levels'),
          ),
          ExerciseChip(tr('Taslak', 'Draft'), warn: true),
        ],
      ),
      hint: tr('Ezgi $tonic ile başlar.', 'It starts on $tonic.'),
      listenKey: const Key('dictation_play'),
      resultKey: const Key('dictation_result'),
      target: _melody,
      answer: _answer,
      marks: marks,
      nameOf: (pc) => PitchClass.name(pc, notation),
      heard: !_requiresListening || _heard,
      listening: _listening,
      canListen: true,
      sound: _sounding ? _playRevision : null,
      comparing: _comparing,
      failed: _listenFailed,
      keyboard: PianoAnswer(
        key: const Key('dictation_piano'),
        height: compactStage(context) ? 140 : 170,
        enabled: {for (final p in PitchClass.whiteKeys) p},
        correct: null,
        wrong: const {},
        notation: notation,
        onTap: marks == null && _canAnswer ? _tap : null,
      ),
      onListen: _play,
      onUndo: marks == null && _answer.isNotEmpty
          ? () => setState(_answer.removeLast)
          : null,
      onCheck: _check,
      onNext: _next,
      nextLabel: tr('Yeni ezgi', 'New melody'),
      onCompare: _compare,
      onRetry: _retry,
      onBead: _hear,
    );
  }
}
