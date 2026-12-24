import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/perception/melodic_dictation.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../quiz/quiz_view.dart' show PianoAnswer;
import '../ui/kit.dart';
import '../ui/shrink_or_scroll.dart';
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

/// Said on the page itself: the choir list has no tag per row.
String get _draftNote => tr(
  'Taslak: eğitimci onayı bekliyor, sonucu not sayılmaz.',
  'Draft: awaiting an educator, the result is not a mark.',
);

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
  List<bool>? _marks;
  bool _ready = false;
  ReferenceClipPlayer? _player;
  bool _heard = false;
  bool _listening = false;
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
      _listening = false;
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

  Future<void> _listen() async {
    if (!_requiresListening || !_active || _listening) return;
    final audio = TrainerScope.read(context).audio;
    final revision = ++_playRevision;
    setState(() {
      _listening = true;
      _listenFailed = false;
    });
    bool current() => mounted && revision == _playRevision;
    var completed = false;
    try {
      final wav = await audio.render(dictationSound(_melody));
      if (!current()) return;
      final player = _player ??=
          widget.player ?? JustAudioClipPlayer(requireNaturalCompletion: true);
      final handle = await player.playWav(wav.encode());
      await handle.completed;
      completed = true;
    } catch (_) {
      if (current()) _player?.stop().ignore();
    } finally {
      if (current()) {
        setState(() {
          _listening = false;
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
    final marks = dictationMarks(_answer, _melody);
    setState(() => _marks = marks);
    if (marks.every((m) => m) && _level + 1 < melodicDictationLengths.length) {
      saveDictationLevel(
        TrainerScope.read(context),
        melodicDictationKey,
        _level + 1,
      );
    }
  }

  void _next() {
    if (_listening) {
      ++_playRevision;
      _listening = false;
      _player?.stop().ignore();
    }
    setState(() {
      _level = _levelOf(TrainerScope.read(context));
      _newMelody();
    });
    _play();
  }

  void _retry() => setState(() {
    _answer.clear();
    _marks = null;
  });

  @override
  Widget build(BuildContext context) {
    final notation = TrainerScope.of(context).store.notation;
    final marks = _marks;
    final allRight = marks != null && marks.every((m) => m);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(title: tr('Ezgi diktesi', 'Melodic dictation')),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Tag(
                        tr(
                          'SEVİYE ${_level + 1}/${melodicDictationLengths.length} · ${_melody.length} NOTA',
                          'LEVEL ${_level + 1}/${melodicDictationLengths.length} · ${_melody.length} NOTES',
                        ),
                        color: TC.koro,
                      ),
                      const SizedBox(height: 8),
                      Text(_draftNote, style: TT.small),
                      const SizedBox(height: 10),
                      Text(
                        tr(
                          'Ezgiyi dinle; ${PitchClass.name(0, notation)} ile başlar. '
                              'Notaları sırayla klavyeden seç.',
                          'Listen; it starts on ${PitchClass.name(0, notation)}. '
                              'Tap its notes in order.',
                        ),
                        style: TT.body,
                      ),
                      const SizedBox(height: 14),
                      _Slots(
                        length: _melody.length,
                        answer: _answer,
                        marks: marks,
                        target: _melody,
                        notation: notation,
                      ),
                      const SizedBox(height: 16),
                      PianoAnswer(
                        key: const Key('dictation_piano'),
                        enabled: {for (final p in PitchClass.whiteKeys) p},
                        correct: null,
                        wrong: const {},
                        notation: notation,
                        onTap: marks == null && _canAnswer ? _tap : null,
                      ),
                      const SizedBox(height: 16),
                      if (marks != null)
                        Text(
                          allRight
                              ? tr('Hepsi doğru!', 'All correct!')
                              : tr(
                                  '${marks.where((m) => m).length}/${marks.length} nota doğru. '
                                      'Doğrusu altında yazıyor.',
                                  '${marks.where((m) => m).length}/${marks.length} notes right. '
                                      'The melody is written underneath.',
                                ),
                          key: const Key('dictation_result'),
                          style: TT.title.copyWith(
                            color: allRight ? TC.limeDeep : TC.ink,
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (_listenFailed)
                        Text(
                          tr(
                            'Dinleme tamamlanmadı. Yeniden dinleyebilirsin.',
                            'Playback did not finish. You can listen again.',
                          ),
                          style: TT.small,
                        ),
                      ..._links(allRight),
                      Text(
                        tr(
                          'Dokunmalı pratik · puan değil',
                          'Tap practice · not a score',
                        ),
                        style: TT.small,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // The main button under the scroll: always on screen, and in
            // the same place before and after checking.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: marks == null
                  ? BigButton(
                      key: const Key('dictation_check'),
                      label: tr('Kontrol et', 'Check'),
                      icon: Ic.check,
                      onPressed: _canAnswer && _answer.length == _melody.length
                          ? _check
                          : null,
                    )
                  : BigButton(
                      key: const Key('dictation_next'),
                      label: tr('Yeni ezgi', 'New melody'),
                      icon: Ic.arrowRight,
                      onPressed: _next,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _links(bool allRight) {
    final marks = _marks;
    if (marks == null) {
      return [
        TextLink(
          tr('Ezgiyi dinle', 'Play the melody'),
          key: const Key('dictation_play'),
          onTap: _play,
        ),
        if (_answer.isNotEmpty)
          TextLink(
            tr('Son notayı sil', 'Remove the last note'),
            key: const Key('dictation_undo'),
            onTap: () => setState(_answer.removeLast),
          ),
      ];
    }
    return [
      if (!allRight)
        TextLink(
          tr('Bu ezgiyi tekrar dene', 'Try this melody again'),
          key: const Key('dictation_retry'),
          onTap: _retry,
        ),
      TextLink(
        tr('Ezgiyi dinle', 'Play the melody'),
        key: const Key('dictation_play'),
        onTap: _play,
      ),
    ];
  }
}

class _Slots extends StatelessWidget {
  const _Slots({
    required this.length,
    required this.answer,
    required this.marks,
    required this.target,
    required this.notation,
  });
  final int length;
  final List<int> answer;
  final List<bool>? marks;
  final List<int> target;
  final NoteNotation notation;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 6,
    runSpacing: 6,
    children: [
      for (var i = 0; i < length; i++)
        Column(
          key: Key('dictation_slot_$i'),
          children: [
            Container(
              width: 46,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: switch (marks) {
                  null => TC.card,
                  final m => m[i] ? TC.limeSoft : TC.coralSoft,
                },
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: TC.line),
              ),
              child: Text(
                i < answer.length ? PitchClass.name(answer[i], notation) : '·',
                style: TT.title.copyWith(color: TC.ink),
              ),
            ),
            // The right note's row is held from the start, so checking
            // never moves the keys below.
            HeldRoom(
              visible: marks != null && !marks![i],
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  PitchClass.name(target[i], notation),
                  style: TT.small.copyWith(color: TC.limeDeep),
                ),
              ),
            ),
          ],
        ),
    ],
  );
}
