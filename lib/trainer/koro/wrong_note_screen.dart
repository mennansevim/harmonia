import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/ui/stage_tone.dart' show StageTheme;
import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../domain/lang.dart';
import '../../domain/perception/famous_tunes.dart';
import '../../domain/perception/wrong_note.dart';
import '../app/scope.dart';
import '../audio/trainer_audio.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../learn/compare_buttons.dart';
import '../ui/bead_scene.dart';
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/shrink_or_scroll.dart';

/// The sound of a melody, notes separated slightly so repeated ones are heard
/// as two.
SoundSpec tuneSound(List<TuneNote> notes, double secondsPerBeat) => SoundSpec([
  for (final n in notes)
    ToneEvent(n.startBeat * secondsPerBeat, n.beats * secondsPerBeat * 0.96, [
      n.midi,
    ]),
]);

/// OYUN-HATA-01 "Yanlış notayı bul": a well-known melody plays with one
/// changed note; its notes light up as numbered beads and the learner says
/// which one was wrong. Listening only, no microphone. Practice: it stores
/// the difficulty reached and that a session happened, nothing else.
class WrongNoteScreen extends StatefulWidget {
  const WrongNoteScreen({super.key, this.random, this.length = 6});
  final math.Random? random;
  final int length;

  /// Right answers without help that open the next difficulty.
  static int passFor(int length) => (length * 5 / 6).ceil();

  @override
  State<WrongNoteScreen> createState() => _WrongNoteScreenState();
}

enum _Stage { intro, question, result }

class _Answer {
  const _Answer(this.question, this.picked, this.assisted);
  final WrongNoteQuestion question;
  final int picked;

  /// The learner heard the right melody before answering.
  final bool assisted;
  bool get correct => picked == question.wrongIndex;
}

class _WrongNoteScreenState extends State<WrongNoteScreen>
    with SingleTickerProviderStateMixin {
  late final math.Random _random = widget.random ?? math.Random();
  late final AnimationController _clock = AnimationController(
    vsync: this,
    // It times the tune, not a movement: "reduce motion" must not shorten it.
    animationBehavior: AnimationBehavior.preserve,
  );
  final _page = ScrollController();
  late final AppLifecycleListener _lifecycle;
  TrainerAudio? _audio;

  var _stage = _Stage.intro;
  int? _level;
  List<WrongNoteQuestion> _round = const [];
  final _answers = <_Answer>[];
  var _index = 0;
  int? _picked;

  /// The altered melody was heard to its end at least once.
  var _heard = false;
  var _assisted = false;
  var _failed = false;

  /// Which melody the clock is lighting up; null while nothing plays.
  bool? _playingCorrect;

  /// Changes with every melody that starts, for the stage.
  var _starts = 0;

  /// A melody was asked for and has not started yet (display only).
  var _asked = false;
  var _epoch = 0;

  WrongNoteQuestion get _question => _round[_index];
  bool get _answered => _answers.length > _index;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _stop);
    _clock.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      setState(() {
        if (_playingCorrect == false) _heard = true;
        _playingCorrect = null;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = TrainerScope.of(context);
    _audio = scope.audio;
    _level ??= scope.store.wrongNoteLevel.clamp(0, wrongNoteLevels.length - 1);
  }

  @override
  void dispose() {
    _epoch++;
    _lifecycle.dispose();
    _clock.dispose();
    _page.dispose();
    unawaited(_audio?.stop());
    super.dispose();
  }

  void _stop() {
    _epoch++;
    _clock.stop();
    unawaited(_audio?.stop());
    if (mounted) {
      setState(() {
        _asked = false;
        _playingCorrect = null;
      });
    }
  }

  Future<void> _play({required bool correct}) async {
    final audio = _audio!;
    final q = _question;
    final epoch = ++_epoch;
    final notes = correct ? q.correct : q.played;
    final last = notes.last;
    _clock.stop();
    setState(() {
      _failed = false;
      _asked = true;
      _playingCorrect = null;
      if (correct && !_answered) _assisted = true;
    });
    await audio.play(tuneSound(notes, q.secondsPerBeat), evenLevels: true);
    if (!mounted || epoch != _epoch) return;
    // [TrainerAudio.play] returns when the sound starts and clears [playing]
    // when it could not.
    if (!audio.playing.value) {
      setState(() {
        _failed = true;
        _asked = false;
      });
      return;
    }
    setState(() {
      _asked = false;
      _playingCorrect = correct;
      _starts++;
    });
    _clock.duration = Duration(
      milliseconds: ((last.startBeat + last.beats) * q.secondsPerBeat * 1000)
          .round(),
    );
    unawaited(_clock.forward(from: 0));
  }

  void _start() {
    final recent = {for (final q in _round) q.tune.id};
    setState(() {
      _round = buildWrongNoteRound(
        _level!,
        _random,
        count: widget.length,
        recent: recent,
      );
      _answers.clear();
      _index = 0;
      _stage = _Stage.question;
      _resetQuestion();
    });
    _play(correct: false);
  }

  void _resetQuestion() {
    _picked = null;
    _heard = false;
    _assisted = false;
    _failed = false;
  }

  void _confirm() {
    final picked = _picked;
    if (picked == null || _answered) return;
    _stop();
    setState(() => _answers.add(_Answer(_question, picked, _assisted)));
    showStage(context, _page);
  }

  void _next() {
    _stop();
    if (_index < _round.length - 1) {
      setState(() {
        _index++;
        _resetQuestion();
      });
      showStage(context, _page);
      _play(correct: false);
      return;
    }
    final store = TrainerScope.of(context).store;
    final next = _level! + 1;
    if (_passed &&
        next > store.wrongNoteLevel &&
        next < wrongNoteLevels.length) {
      store.wrongNoteLevel = next;
    }
    store.recordSession();
    setState(() => _stage = _Stage.result);
  }

  int get _alone => _answers.where((a) => a.correct && !a.assisted).length;
  bool get _passed => _alone >= WrongNoteScreen.passFor(widget.length);

  @override
  Widget build(BuildContext context) => switch (_stage) {
    _Stage.intro => _intro(context),
    _Stage.question => _questionPage(context),
    _Stage.result => _result(context),
  };

  static String get _name => tr('Yanlış notayı bul', 'Find the wrong note');
  static String get _kind => tr('Oyun', 'Game');

  Widget _intro(BuildContext context) {
    final open = TrainerScope.of(
      context,
    ).store.wrongNoteLevel.clamp(0, wrongNoteLevels.length - 1);
    return _plain(
      header: ExerciseHeader(title: _name, category: _kind),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: PageTitle(
              tr('Hangi nota değişti?', 'Which note was changed?'),
              subtitle: tr(
                'Bildiğin bir ezgi çalacak. İçinde tek bir nota bilerek '
                    'değiştirildi. Kaçıncı sesti?',
                'A tune you know will play. One single note in it was changed '
                    'on purpose. Which one was it?',
              ),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(tr('Zorluk', 'Difficulty'), style: TT.section),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < wrongNoteLevels.length; i++)
                  _LevelRow(
                    index: i,
                    selected: i == _level,
                    locked: i > open,
                    onTap: () => setState(() => _level = i),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              children: [
                BigButton(
                  key: const Key('wrong_note_start'),
                  label: tr('Başla', 'Start'),
                  onPressed: _start,
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    '${widget.length} ezgi · mikrofonsuz',
                    '${widget.length} tunes · no microphone',
                  ),
                  style: TT.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The page before and after the questions, in the game's colour.
  Widget _plain({required Widget header, required Widget child}) =>
      ExercisePage(
        tone: StageTone.writing,
        header: header,
        body: FitOrScroll(child: child),
      );

  Widget _questionPage(BuildContext context) {
    final answered = _answered;
    return ExercisePage(
      tone: StageTone.writing,
      header: ExerciseHeader(
        title: _name,
        category: _kind,
        progress: (_index + (answered ? 1 : 0)) / _round.length,
        counter: '${_index + 1}/${_round.length}',
      ),
      // A Builder: heights are measured with the text style in effect under
      // the Scaffold.
      body: Builder(
        builder: (context) =>
            StagePage(controller: _page, stage: _stageOf(context)),
      ),
      pinned: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
          child: _actions(),
        ),
      ],
    );
  }

  /// The one main button; once there is something else to press, listening
  /// moves to the square beside it.
  Widget _actions() {
    final busy = _asked || _playingCorrect != null;
    if (!_answered && !_heard) {
      return BigButton(
        key: const Key('wrong_note_listen'),
        label: busy ? tr('Çalıyor…', 'Playing…') : tr('Dinle', 'Listen'),
        icon: Ic.volume2,
        onPressed: busy ? null : () => _play(correct: false),
      );
    }
    return Row(
      children: [
        ListenAgainButton(
          key: const Key('wrong_note_listen'),
          label: tr('Yeniden dinle', 'Hear it again'),
          onPressed: busy && !_answered ? null : () => _play(correct: false),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _answered
              ? BigButton(
                  key: const Key('wrong_note_next'),
                  label: _index == _round.length - 1
                      ? tr('Sonucu gör', 'See the result')
                      : tr('Sonraki', 'Next'),
                  icon: Ic.arrowRight,
                  onPressed: _next,
                )
              : BigButton(
                  key: const Key('wrong_note_confirm'),
                  label: _picked == null
                      ? tr('Hatalı sesi seç', 'Pick the wrong note')
                      : tr(
                          '${_picked! + 1}. ses hatalıydı',
                          'Note ${_picked! + 1} was wrong',
                        ),
                  onPressed: _picked == null ? null : _confirm,
                ),
        ),
      ],
    );
  }

  Widget _stageOf(BuildContext context) {
    final q = _question;
    final answer = _answered ? _answers[_index] : null;
    final question = tr('Hangi nota değişti?', 'Which note was changed?');
    final first = tr('Önce sonuna kadar dinle', 'Listen to the end first');
    final pick = tr('Değişen boncuğa dokun', 'Tap the bead that changed');
    final failed = tr(
      'Ses çalınamadı. Yeniden dene.',
      'The sound could not play. Try again.',
    );
    // The longest of each kind, so that its room says nothing.
    final told = [
      _verdict(q.length, right: true),
      _verdict(q.length, near: true),
      _verdict(q.length),
    ];
    final (line, key) = _failed
        ? (failed, 'wrong_note_failed')
        : answer != null
        ? (_names(q), 'wrong_note_names')
        : (_heard ? pick : first, 'wrong_note_line');
    final hold = !largeText(context);
    final width = MediaQuery.sizeOf(context).width - 2 * 16;
    final titles = [question, ...told];
    return JellyStage(
      caps: q.tune.title,
      capsKey: const Key('wrong_note_title'),
      title: answer == null
          ? question
          : _verdict(
              q.wrongNumber,
              right: answer.correct,
              near: (answer.picked - q.wrongIndex).abs() == 1,
            ),
      titleKey: answer == null ? null : const Key('wrong_note_feedback'),
      titleRoom: hold ? titles : const [],
      titleSize: stageTitleSize(context, titles),
      text: line,
      textKey: Key(key),
      textRoom: hold ? [first, failed, _longestNames] : const [],
      minScene: math.max(
        compactStage(context) ? 108 : 150,
        BeadScene.heightFor(width, q.length, bandHeight: 12),
      ),
      scene: BeadScene(
        beads: _beads(q, answer),
        shaped: answer != null,
        onsets: [for (final n in q.correct) n.startBeat * q.secondsPerBeat],
        sound: _playingCorrect == null ? null : _starts,
        bandHeight: 12,
        keyOf: (i) => Key('wrong_note_bead_${i + 1}'),
        onTap: _heard && answer == null
            ? (i) => setState(() => _picked = i)
            : null,
      ),
      band: _band(context, width - 2 * 12, answer),
    );
  }

  /// Help before the answer, the two versions after it: one place for both,
  /// so nothing moves in between.
  Widget _band(BuildContext context, double width, _Answer? answer) {
    final hold = !largeText(context);
    final help = BandPill(
      key: const Key('wrong_note_hint'),
      label: _assisted
          ? tr(
              'Doğrusunu yine dinle · yardımlı',
              'Hear the right one again · with help',
            )
          : tr(
              'Ezgiyi bilmiyor musun? Doğrusunu dinle',
              'Not sure of the tune? Hear it right',
            ),
      playing: answer == null && _playingCorrect == true,
      onTap: () => _play(correct: true),
    );
    final both = CompareButtons(
      width: width,
      labels: (tr('Hatalı hâli', 'With the mistake'), tr('Doğrusu', 'Right')),
      keyOf: (side) => Key(
        side == CompareSide.correct
            ? 'wrong_note_hear_right'
            : 'wrong_note_hear_wrong',
      ),
      playing: answer == null
          ? null
          : switch (_playingCorrect) {
              null => null,
              true => CompareSide.correct,
              false => CompareSide.chosen,
            },
      onPlay: (side) => _play(correct: side == CompareSide.correct),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        if (hold || answer == null)
          HeldRoom(visible: answer == null, child: help),
        if (hold || answer != null)
          HeldRoom(visible: answer != null, child: both),
      ],
    );
  }

  /// All alike before the answer: no height, size or colour gives anything
  /// away. After it the string is the tune, with the changed note where it
  /// sounded and a ring where the other version lies.
  List<Bead> _beads(WrongNoteQuestion q, _Answer? answer) {
    final all = [...q.correct, ...q.played].map((n) => n.midi);
    final low = all.reduce(math.min);
    final span = math.max(1, all.reduce(math.max) - low);
    double height(int midi) => 2 * (midi - low) / span - 1;
    final right = _playingCorrect == true;
    return [
      for (final (i, n) in q.correct.indexed)
        () {
          final changed = answer != null && i == q.wrongIndex;
          final mine = answer != null && i == answer.picked;
          return Bead(
            text: '${i + 1}',
            ring: answer == null ? i == _picked : mine && !changed,
            height: height(changed && !right ? q.wrongMidi : n.midi),
            ghost: changed ? height(right ? q.wrongMidi : q.rightMidi) : null,
            mood: !changed
                ? BeadMood.calm
                : answer.correct
                ? BeadMood.right
                : BeadMood.shifted,
            mark: changed
                ? BeadMark.check
                : mine
                ? BeadMark.cross
                : BeadMark.none,
            spoken:
                tr('${i + 1}. ses', 'Note ${i + 1}') +
                (changed
                    ? tr(', hatalı olan buydu', ', this was the wrong one')
                    : mine
                    ? tr(', senin cevabın', ', your answer')
                    : ''),
          );
        }(),
    ];
  }

  static String _verdict(int n, {bool right = false, bool near = false}) =>
      right
      ? tr('Doğru, $n.\u00A0ses hatalıydı', 'Right, note $n was wrong')
      : near
      ? tr('Yaklaştın, $n.\u00A0sesti', 'Close, it was note $n')
      : tr('Hatalı olan $n.\u00A0sesti', 'It was note $n');

  /// What was changed, in words: both note names and the distance.
  String _names(WrongNoteQuestion q) {
    final notation = TrainerScope.of(context).store.notation;
    String name(int midi) =>
        PitchClass.spelled(midi, notation, sharp: q.sharpFor(midi));
    return _changed(
      name(q.rightMidi),
      name(q.wrongMidi),
      q.wrongMidi - q.rightMidi,
    );
  }

  static String _changed(String right, String wrong, int by) => tr(
    '$right yerine $wrong çalındı: ${_distanceTr(by)}.',
    '$wrong was played instead of $right: ${_distanceEn(by)}.',
  );

  static String _distanceTr(int semitones) {
    final n = semitones.abs();
    final size = n == 1
        ? 'yarım ses'
        : n.isEven
        ? '${n ~/ 2} tam ses'
        : '${n ~/ 2} buçuk ses';
    return '$size ${semitones > 0 ? 'tiz' : 'pes'}';
  }

  static String _distanceEn(int semitones) {
    final n = semitones.abs();
    return '$n ${n == 1 ? 'semitone' : 'semitones'} '
        '${semitones > 0 ? 'higher' : 'lower'}';
  }

  /// Holds the room of any [_names].
  static String get _longestNames => _changed('Sol♯', 'Sol♯', -5);

  Widget _result(BuildContext context) {
    final right = _answers.where((a) => a.correct).length;
    final helped = right - _alone;
    final last = _level == wrongNoteLevels.length - 1;
    final need = WrongNoteScreen.passFor(widget.length);
    return _plain(
      header: ExerciseHeader(title: _name, category: _kind),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$right / ${_answers.length}',
                  key: const Key('wrong_note_score'),
                  style: TT.h1,
                ),
                const SizedBox(height: 6),
                Text(
                  _passed
                      ? last
                            ? tr(
                                'En zor kademeyi de geçtin.',
                                'You passed the hardest step too.',
                              )
                            : tr(
                                'Sıradaki zorluk açıldı.',
                                'The next difficulty is open.',
                              )
                      : last
                      ? tr(
                          'Bu kademe için yardımsız $need doğru gerekiyor.',
                          'This step takes $need right answers without help.',
                        )
                      : tr(
                          'Sıradaki zorluk, yardımsız $need doğruyla açılır.',
                          'The next difficulty opens at $need right answers '
                              'without help.',
                        ),
                  style: TT.body,
                ),
                if (helped > 0)
                  Text(
                    tr(
                      '$helped doğru cevap yardımlıydı.',
                      helped == 1
                          ? '1 right answer had help.'
                          : '$helped right answers had help.',
                    ),
                    key: const Key('wrong_note_helped'),
                    style: TT.body,
                  ),
                const SizedBox(height: 18),
                for (final a in _answers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(
                          a.correct ? Ic.circleCheck : Ic.circleX,
                          color: a.correct ? TC.green : TC.red,
                          size: 20,
                          semanticLabel: a.correct
                              ? tr('Doğru', 'Right')
                              : tr('Yanlış', 'Wrong'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(a.question.tune.title, style: TT.title),
                        ),
                        Text(
                          tr(
                            '${a.question.wrongNumber}. ses',
                            'note ${a.question.wrongNumber}',
                          ),
                          style: TT.small,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(
              children: [
                BigButton(
                  key: const Key('wrong_note_again'),
                  label: _passed && !last
                      ? tr('Sıradaki zorluğu dene', 'Try the next difficulty')
                      : tr('Yeni ezgilerle oyna', 'Play with new tunes'),
                  onPressed: () {
                    if (_passed && !last) _level = _level! + 1;
                    _start();
                  },
                ),
                const SizedBox(height: 4),
                TextLink(
                  key: const Key('wrong_note_done'),
                  tr('Bitti', 'Done'),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.index,
    required this.selected,
    required this.locked,
    required this.onTap,
  });
  final int index;
  final bool selected, locked;
  final VoidCallback onTap;

  String get _text => switch (index) {
    0 => tr('Hata hemen göze çarpar', 'The mistake stands out'),
    1 => tr('Hata doğru sese yakın', 'The mistake is close to the note'),
    2 => tr('Hata ezgiye uyuyor', 'The mistake fits the key'),
    _ => tr('Uzun ezgi, ince hata', 'Long tune, small mistake'),
  };

  @override
  Widget build(BuildContext context) {
    final stage = StageTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        enabled: !locked,
        label:
            '${index + 1}. $_text'
            '${locked ? tr(', kilitli', ', locked') : ''}',
        excludeSemantics: true,
        onTap: locked ? null : onTap,
        child: AppCard(
          key: Key('wrong_note_level_$index'),
          lift: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          color: selected ? stage.soft : null,
          border: selected ? stage.ink : TC.line,
          onTap: locked ? null : onTap,
          child: Row(
            children: [
              Text(
                '${index + 1}',
                style: TT.h3.copyWith(color: locked ? TC.muted : stage.ink),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _text,
                  style: TT.title.copyWith(color: locked ? TC.muted : TC.ink),
                ),
              ),
              if (locked)
                Icon(Ic.lock, size: 16, color: TC.muted)
              else if (selected)
                Icon(Ic.check, size: 18, color: stage.ink),
            ],
          ),
        ),
      ),
    );
  }
}
