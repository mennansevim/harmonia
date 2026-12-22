import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../domain/perception/famous_tunes.dart';
import '../../domain/perception/wrong_note.dart';
import '../app/scope.dart';
import '../audio/trainer_audio.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../quiz/listen_disc.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';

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
  late final AnimationController _clock = AnimationController(vsync: this);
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
    unawaited(_audio?.stop());
    super.dispose();
  }

  void _stop() {
    _epoch++;
    _clock.stop();
    unawaited(_audio?.stop());
    if (mounted) setState(() => _playingCorrect = null);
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
      _playingCorrect = null;
      if (correct && !_answered) _assisted = true;
    });
    await audio.play(tuneSound(notes, q.secondsPerBeat), evenLevels: true);
    if (!mounted || epoch != _epoch) return;
    // [TrainerAudio.play] returns when the sound starts and clears [playing]
    // when it could not.
    if (!audio.playing.value) {
      setState(() => _failed = true);
      return;
    }
    setState(() => _playingCorrect = correct);
    _clock.duration = Duration(
      milliseconds: ((last.startBeat + last.beats) * q.secondsPerBeat * 1000)
          .round(),
    );
    unawaited(_clock.forward(from: 0));
  }

  /// The note sounding now, or null in a rest and when nothing plays.
  int? get _active {
    if (_playingCorrect == null) return null;
    final seconds =
        _clock.value * (_clock.duration?.inMicroseconds ?? 0) / 1000000;
    final beat = seconds / _question.secondsPerBeat;
    for (final (i, n) in _question.correct.indexed) {
      if (beat >= n.startBeat && beat < n.startBeat + n.beats) return i;
    }
    return null;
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
  }

  void _next() {
    _stop();
    if (_index < _round.length - 1) {
      setState(() {
        _index++;
        _resetQuestion();
      });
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: SafeArea(
      child: switch (_stage) {
        _Stage.intro => _intro(context),
        _Stage.question => _questionPage(context),
        _Stage.result => _result(context),
      },
    ),
  );

  Widget _intro(BuildContext context) {
    final open = TrainerScope.of(
      context,
    ).store.wrongNoteLevel.clamp(0, wrongNoteLevels.length - 1);
    return FitOrScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TopBar(title: tr('Oyun', 'Game')),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: PageTitle(
              tr('Yanlış notayı bul', 'Find the wrong note'),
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

  Widget _questionPage(BuildContext context) {
    final q = _question;
    final answer = _answered ? _answers[_index] : null;
    return FitOrScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TopBar(
            title: tr('Yanlış notayı bul', 'Find the wrong note'),
            progress: (_index + (answer == null ? 0 : 1)) / _round.length,
            counter: '${_index + 1} / ${_round.length}',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Semantics(
              header: true,
              child: Text(
                q.tune.title,
                key: const Key('wrong_note_title'),
                style: TT.h2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (answer == null) ...[
            const Spacer(),
            Center(
              child: ListenDisc(
                color: TC.koro,
                playing: _audio!.playing,
                onTap: () => _play(correct: false),
                label: tr('Ezgiyi dinle', 'Play the tune'),
              ),
            ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Text(
                  tr(
                    'Ses çalınamadı. Yeniden denemek için düğmeye dokun.',
                    'The sound could not play. Tap the button to try again.',
                  ),
                  key: const Key('wrong_note_failed'),
                  textAlign: TextAlign.center,
                  style: TT.body.copyWith(color: TC.red),
                ),
              ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _Feedback(answer: answer),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _Compare(
                question: q,
                playing: _playingCorrect,
                active: _clock,
                activeNote: () => _active,
                onPlay: (correct) => _play(correct: correct),
              ),
            ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Text(
                  tr(
                    'Ses çalınamadı. Yeniden dene.',
                    'The sound could not play. Try again.',
                  ),
                  key: const Key('wrong_note_failed'),
                  style: TT.body.copyWith(color: TC.red),
                ),
              ),
          ],
          const Spacer(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AnimatedBuilder(
              animation: _clock,
              builder: (context, _) {
                final active = _active;
                return Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < q.length; i++)
                      _Bead(
                        number: i + 1,
                        active: i == active,
                        selected: i == _picked,
                        mark: answer == null
                            ? null
                            : i == q.wrongIndex
                            ? true
                            : i == answer.picked
                            ? false
                            : null,
                        onTap: _heard && answer == null
                            ? () {
                                tapHaptic(context);
                                setState(() => _picked = i);
                              }
                            : null,
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Column(
              children: answer == null
                  ? [
                      TextLink(
                        key: const Key('wrong_note_hint'),
                        _assisted
                            ? tr(
                                'Doğrusunu yine dinle · yardımlı',
                                'Hear the right one again · with help',
                              )
                            : tr(
                                'Ezgiyi bilmiyor musun? Doğrusunu dinle',
                                'Not sure of the tune? Hear it right',
                              ),
                        onTap: () => _play(correct: true),
                      ),
                      const SizedBox(height: 4),
                      BigButton(
                        key: const Key('wrong_note_confirm'),
                        label: _picked != null
                            ? tr(
                                '${_picked! + 1}. ses hatalıydı',
                                'Note ${_picked! + 1} was wrong',
                              )
                            : _heard
                            ? tr('Hatalı sesi seç', 'Pick the wrong note')
                            : tr('Önce sonuna kadar dinle', 'Listen first'),
                        onPressed: _picked == null ? null : _confirm,
                      ),
                    ]
                  : [
                      BigButton(
                        key: const Key('wrong_note_next'),
                        label: _index == _round.length - 1
                            ? tr('Sonucu gör', 'See the result')
                            : tr('Sıradaki ezgi', 'Next tune'),
                        onPressed: _next,
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _result(BuildContext context) {
    final right = _answers.where((a) => a.correct).length;
    final helped = right - _alone;
    final last = _level == wrongNoteLevels.length - 1;
    final need = WrongNoteScreen.passFor(widget.length);
    return FitOrScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TopBar(title: tr('Yanlış notayı bul', 'Find the wrong note')),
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
  Widget build(BuildContext context) => Padding(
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
        color: selected ? TC.primarySoft : null,
        border: selected ? TC.primary : TC.line,
        onTap: locked ? null : onTap,
        child: Row(
          children: [
            Text(
              '${index + 1}',
              style: TT.h3.copyWith(color: locked ? TC.muted : TC.primary),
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
              Icon(Ic.check, size: 18, color: TC.primary),
          ],
        ),
      ),
    ),
  );
}

/// One numbered note. All look the same before the answer: no height, length
/// or colour gives anything away.
class _Bead extends StatelessWidget {
  const _Bead({
    required this.number,
    required this.active,
    required this.selected,
    required this.mark,
    required this.onTap,
  });
  final int number;
  final bool active, selected;

  /// After the answer: true on the changed note, false on a wrong pick.
  final bool? mark;
  final VoidCallback? onTap;

  static const size = 48.0;

  @override
  Widget build(BuildContext context) {
    final fill = active
        ? TC.primary
        : switch (mark) {
            true => TC.greenSoft,
            false => TC.coralSoft,
            null => selected ? TC.primarySoft : TC.card,
          };
    final edge = switch (mark) {
      true => TC.green,
      false => TC.red,
      null => selected || active ? TC.primary : TC.line,
    };
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label:
          tr('$number. ses', 'Note $number') +
          switch (mark) {
            true => tr(', hatalı olan buydu', ', this was the wrong one'),
            false => tr(', senin cevabın', ', your answer'),
            null => '',
          },
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        key: Key('wrong_note_bead_$number'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(
              color: edge,
              width: mark != null || selected ? 2.5 : 1,
            ),
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: active ? TC.contrastOn(TC.primary) : TC.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What was right, in words: the number, both note names and the distance.
class _Feedback extends StatelessWidget {
  const _Feedback({required this.answer});
  final _Answer answer;

  @override
  Widget build(BuildContext context) {
    final q = answer.question;
    final notation = TrainerScope.of(context).store.notation;
    String name(int midi) =>
        PitchClass.spelled(midi, notation, sharp: q.sharpFor(midi));
    final right = name(q.rightMidi);
    final wrong = name(q.wrongMidi);
    final near = (answer.picked - q.wrongIndex).abs() == 1;
    final n = q.wrongNumber;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PopIn(
                child: Icon(
                  answer.correct ? Ic.circleCheckFilled : Ic.circleXFilled,
                  color: answer.correct ? TC.green : TC.red,
                  size: 26,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  answer.correct
                      ? tr(
                          'Doğru, $n.\u00A0ses hatalıydı',
                          'Right, note $n was wrong',
                        )
                      : near
                      ? tr(
                          'Çok yaklaştın, hatalı olan $n.\u00A0sesti',
                          'Very close, it was note $n',
                        )
                      : tr('Hatalı olan $n.\u00A0sesti', 'It was note $n'),
                  key: const Key('wrong_note_feedback'),
                  style: TT.h3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              '$right yerine $wrong çalındı: '
                  '${_distanceTr(q.wrongMidi - q.rightMidi)}.',
              '$wrong was played instead of $right: '
                  '${_distanceEn(q.wrongMidi - q.rightMidi)}.',
            ),
            key: const Key('wrong_note_names'),
            style: TT.body,
          ),
        ],
      ),
    );
  }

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
}

/// The two versions side by side: drawn as one line, playable one by one.
class _Compare extends StatelessWidget {
  const _Compare({
    required this.question,
    required this.playing,
    required this.active,
    required this.activeNote,
    required this.onPlay,
  });
  final WrongNoteQuestion question;

  /// True while the right melody plays, false for the altered one.
  final bool? playing;
  final Listenable active;
  final int? Function() activeNote;
  final ValueChanged<bool> onPlay;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
    child: Column(
      children: [
        Semantics(
          image: true,
          label: tr(
            'Ezginin çizgisi; ${question.wrongNumber}. ses yeşil halkanın '
                'olduğu yerde olmalıydı.',
            'The line of the tune; note ${question.wrongNumber} should have '
                'been at the green ring.',
          ),
          child: AnimatedBuilder(
            animation: active,
            builder: (context, _) => CustomPaint(
              size: const Size(double.infinity, 96),
              painter: _TuneLine(
                question: question,
                active: activeNote(),
                playingCorrect: playing ?? false,
                line: TC.line,
                note: TC.muted,
                now: TC.primary,
                wrong: TC.red,
                right: TC.green,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final correct in const [false, true]) ...[
              if (correct) const SizedBox(width: 10),
              Expanded(
                child: _PlayButton(
                  key: Key(
                    correct ? 'wrong_note_hear_right' : 'wrong_note_hear_wrong',
                  ),
                  label: correct
                      ? tr('Doğrusu', 'Right')
                      : tr('Hatalı hâli', 'With the mistake'),
                  color: correct ? TC.green : TC.red,
                  playing: playing == correct,
                  onTap: () => onPlay(correct),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    super.key,
    required this.label,
    required this.color,
    required this.playing,
    required this.onTap,
  });
  final String label;
  final Color color;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () {
      tapHaptic(context);
      onTap();
    },
    style: TextButton.styleFrom(
      foregroundColor: TC.ink,
      backgroundColor: TC.primarySoft,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(playing ? Ic.audioLines : Ic.play, size: 18, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TT.title.copyWith(height: 1.2),
          ),
        ),
      ],
    ),
  );
}

/// Notes as dots at their height, left to right in time. The changed note is
/// a filled red dot; a green ring shows where it belonged.
class _TuneLine extends CustomPainter {
  const _TuneLine({
    required this.question,
    required this.active,
    required this.playingCorrect,
    required this.line,
    required this.note,
    required this.now,
    required this.wrong,
    required this.right,
  });
  final WrongNoteQuestion question;
  final int? active;
  final bool playingCorrect;
  final Color line, note, now, wrong, right;

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...question.correct, ...question.played];
    var low = all.first.midi, high = all.first.midi;
    for (final n in all) {
      low = math.min(low, n.midi);
      high = math.max(high, n.midi);
    }
    const inset = 9.0;
    final end = question.correct.last.startBeat;
    Offset at(TuneNote n) => Offset(
      inset + (size.width - 2 * inset) * (end == 0 ? 0 : n.startBeat / end),
      size.height -
          inset -
          (size.height - 2 * inset) * (n.midi - low) / math.max(1, high - low),
    );
    final path = Path();
    for (final (i, n) in question.correct.indexed) {
      final p = at(n);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final w = question.wrongIndex;
    for (final (i, n) in question.correct.indexed) {
      if (i == w) continue;
      canvas.drawCircle(
        at(n),
        i == active ? 7 : 5,
        Paint()..color = i == active ? now : note,
      );
    }
    final from = at(question.correct[w]), to = at(question.played[w]);
    canvas
      ..drawLine(
        from,
        to,
        Paint()
          ..color = wrong
          ..strokeWidth = 1.5,
      )
      ..drawCircle(
        from,
        active == w && playingCorrect ? 8.5 : 6.5,
        Paint()
          ..color = right
          ..style = active == w && playingCorrect
              ? PaintingStyle.fill
              : PaintingStyle.stroke
          ..strokeWidth = 2.5,
      )
      ..drawCircle(
        to,
        active == w && !playingCorrect ? 8.5 : 6.5,
        Paint()..color = wrong,
      );
  }

  @override
  bool shouldRepaint(_TuneLine old) =>
      old.active != active ||
      old.question != question ||
      old.playingCorrect != playingCorrect ||
      old.wrong != wrong ||
      old.line != line;
}
