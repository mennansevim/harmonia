import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../application/result_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/perception/melodic_dictation.dart';
import '../../domain/perception/rhythm_dictation.dart';
import '../../infrastructure/audio/click_track.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../domain/music.dart';
import '../quiz/quiz_view.dart' show PianoAnswer;
import '../../features/rhythm_imitation/jelly_scene.dart';
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/shrink_or_scroll.dart';
import 'compare_buttons.dart';

// Seviye 6+ dictation pages (design doc 2026-12-04 §4). Tap answers only:
// nothing here opens the microphone. A finished round is one result in the
// history; leaving early records nothing. Never a level-check part (D3).

String _id() =>
    '${DateTime.now().microsecondsSinceEpoch}-'
    '${Random.secure().nextInt(1 << 32).toRadixString(16)}';

Future<void> _playReferenceToEnd(
  ReferenceClipPlayer player,
  List<int> wav,
  VoidCallback started,
) async {
  final handle = player is JustAudioClipPlayer
      ? await player.playWav(wav, naturalCompletion: true)
      : await player.playWav(wav);
  started();
  await handle.completed;
}

/// A backgrounded dictation cannot earn a listen from a late player event.
mixin _DictationPlayback<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver {
  ReferenceClipPlayer get _clipPlayer;
  bool get _ownsClipPlayer;
  var _playRevision = 0;
  var _audioActive = true;
  var _listening = false;

  /// The clip is really running, not only asked for (display only).
  var _sounding = false;
  var _listenFailed = false;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _audioActive = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_audioActive == active) return;
    setState(() {
      _audioActive = active;
      if (!active && _listening) {
        _listening = false;
        _sounding = false;
        _comparing = null;
        _listenFailed = true;
      }
    });
    if (!active) {
      _playRevision++;
      _clipPlayer.stop().ignore();
    }
  }

  /// The side of the wrong-answer comparison sounding now.
  CompareSide? _comparing;

  /// Plays the learner's answer or the right one: no credit, no budget.
  /// Tapping during a comparison switches to the new sound.
  Future<void> _compare(CompareSide side, List<int> wav) async {
    if (_listening && _comparing == null) return;
    _listening = false;
    _comparing = side;
    await _listenTo(() => wav, () {});
  }

  /// Leaves a running comparison before the next question.
  void _cutComparison() {
    if (_comparing == null) return;
    _playRevision++;
    _listening = false;
    _sounding = false;
    _comparing = null;
    _clipPlayer.stop().ignore();
  }

  Future<void> _listenTo(
    List<int> Function() render,
    VoidCallback credit,
  ) async {
    if (!_audioActive || _listening) return;
    final revision = ++_playRevision;
    setState(() {
      _listening = true;
      _sounding = false;
      _listenFailed = false;
    });
    var completed = false;
    try {
      await _playReferenceToEnd(_clipPlayer, render(), () {
        if (mounted && revision == _playRevision) {
          setState(() => _sounding = true);
        }
      });
      completed = true;
    } catch (_) {
      // Failed or interrupted playback is not a listen.
    }
    if (!mounted || revision != _playRevision) return;
    setState(() {
      _listening = false;
      _sounding = false;
      _comparing = null;
      _listenFailed = !completed;
      if (completed) credit();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playRevision++;
    (_ownsClipPlayer ? _clipPlayer.close() : _clipPlayer.stop()).ignore();
    super.dispose();
  }
}

double _hzOfOffset(MelodicDictationKey key, int offset) =>
    440 * pow(2, (key.tonicMidi + offset - 69) / 12).toDouble();

/// The melody as sound: 0.55 s notes with short gaps.
List<int> renderMelody(
  List<int> offsets, {
  MelodicDictationKey key = MelodicDictationKey.cMajor,
}) => renderToneSequence([
  for (final offset in offsets) (_hzOfOffset(key, offset), 0.55),
], gapsAfter: List.filled(offsets.length, 0.15)).encode();

/// Saves [result] and says whether the history kept it.
Future<bool> _record(ResultHistoryRepository? history, ExerciseResult r) async {
  if (history == null) return true;
  try {
    final outcome = await history.record(
      ResultHistoryEntry(attemptId: r.sessionId, result: r),
    );
    return outcome == RecordOutcome.recorded ||
        outcome == RecordOutcome.duplicate;
  } catch (_) {
    return false;
  }
}

/// The shared result card: how many right, the criterion, then done or
/// one more round.
class _RoundResult extends StatelessWidget {
  const _RoundResult({
    required this.headline,
    required this.clean,
    required this.criterion,
    required this.saved,
    required this.onAgain,
    this.detail,
  });
  final String headline;
  final String? detail;
  final bool clean;
  final String criterion;
  final bool saved;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 12),
      AppCard(
        color: clean ? TC.greenSoft : TC.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(headline, key: const Key('dictation_score'), style: TT.h2),
            if (detail != null) ...[
              const SizedBox(height: 4),
              Text(detail!, style: TT.small),
            ],
            const SizedBox(height: 6),
            Text(
              clean
                  ? tr(
                      'Temiz tur: ölçüt karşılandı.',
                      'Clean round: the criterion is met.',
                    )
                  : tr(
                      'Bu turda ölçüte ulaşmadın. İlk turlarda bu çok '
                          'olağan; kulak tekrarla alışır.',
                      'Not at the criterion this round. That is common '
                          'early on; the ear gets there with practice.',
                    ),
              style: TT.body,
            ),
            const SizedBox(height: 4),
            Text(criterion, style: TT.small),
          ],
        ),
      ),
      if (!saved)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            tr(
              'Sonuç cihaza kaydedilemedi; bu tur ilerlemeye sayılmadı.',
              'The result could not be saved; this round did not count.',
            ),
            style: TT.small.copyWith(color: TC.red),
          ),
        ),
      const SizedBox(height: 18),
      BigButton(
        key: const Key('dictation_done'),
        label: clean ? tr('Devam et', 'Continue') : tr('Bitti', 'Done'),
        onPressed: () => Navigator.of(context).pop(true),
      ),
      const SizedBox(height: 10),
      SoftButton(
        key: const Key('dictation_again'),
        label: tr('Bir tur daha', 'One more round'),
        onPressed: onAgain,
      ),
    ],
  );
}

// ---- Melodic dictation ----

/// Four short melodies from the tonic; the first note is written and locked. Keys
/// are named Do Re Mi (D4). "Kontrol et" marks each note, aligned (K6); a
/// melody counts only when every note is right.
class MelodicDictationPage extends StatefulWidget {
  const MelodicDictationPage({
    super.key,
    required this.level,
    required this.title,
    required this.player,
    required this.isClean,
    this.history,
    this.random,
    this.ownsPlayer = false,
  });
  final MelodicDictationLevel level;
  final String title;
  final ReferenceClipPlayer player;

  /// An owned player is closed on exit; a borrowed one is only stopped.
  final bool ownsPlayer;
  final ResultHistoryRepository? history;
  final bool Function(ExerciseResult) isClean;
  final Random? random;

  @override
  State<MelodicDictationPage> createState() => _MelodicDictationPageState();
}

class _MelodicDictationPageState extends State<MelodicDictationPage>
    with WidgetsBindingObserver, _DictationPlayback<MelodicDictationPage> {
  late final Random _rng = widget.random ?? Random();
  late MelodicDictationRound _round;
  late List<List<int>?> _answers;
  late List<int> _plays;
  int _index = 0;
  final List<int> _answer = [0];
  DictationAlignment? _marks;
  ExerciseResult? _result;
  bool _saved = true;
  bool _closed = false;
  @override
  ReferenceClipPlayer get _clipPlayer => widget.player;
  @override
  bool get _ownsClipPlayer => widget.ownsPlayer;

  /// Answering with degree numbers instead of the keys (Seviye 8+).
  bool _degrees = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _round = MelodicDictationRound.generate(widget.level, _rng);
    _answers = List.filled(_round.melodies.length, null);
    _plays = List.filled(_round.melodies.length, 0);
    _index = 0;
    _answer
      ..clear()
      ..add(0);
    _marks = null;
    _result = null;
    _saved = true;
    _listenFailed = false;
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  List<int> get _melody => _round.melodies[_index];
  String _keyName(MelodicDictationKey key) => switch (key) {
    MelodicDictationKey.cMajor => tr('Do majör', 'C major'),
    MelodicDictationKey.gMajor => tr('Sol majör', 'G major'),
    MelodicDictationKey.fMajor => tr('Fa majör', 'F major'),
    MelodicDictationKey.aMinor => tr('La minör', 'A minor'),
  };
  String _pitchName(int pc) =>
      _round.key == MelodicDictationKey.fMajor && pc == 10
      ? 'Si♭'
      : PitchClass.name(pc, NoteNotation.solfege);
  List<int> _renderNote(int offset) =>
      renderToneSequence([(_hzOfOffset(_round.key, offset), 0.45)]).encode();
  int? get _listensLeft => widget.level.maxListens == null
      ? null
      : widget.level.maxListens! - _plays[_index];

  Future<void> _play(List<int> wav) async {
    if (!_audioActive) return;
    try {
      await widget.player.playWav(wav);
    } catch (_) {}
  }

  Future<void> _listen() async {
    if (_listensLeft == 0 || _marks != null) return;
    await _listenTo(
      () => renderMelody(_melody, key: _round.key),
      () => _plays[_index]++,
    );
  }

  void _tap(int pc) {
    if (_listening ||
        _plays[_index] == 0 ||
        _marks != null ||
        _answer.length >= _melody.length) {
      return;
    }
    setState(() => _answer.add(pc));
    unawaited(_play(_renderNote(pc)));
  }

  void _check() => setState(() {
    _answers[_index] = List.of(_answer);
    _marks = alignDictation(_answer, _melody);
  });

  Future<void> _next() async {
    _cutComparison();
    if (_index < _round.melodies.length - 1) {
      setState(() {
        _index++;
        _answer
          ..clear()
          ..add(0);
        _marks = null;
        _listenFailed = false;
      });
      return;
    }
    final r = MelodicDictationOutcome(
      round: _round,
      answers: _answers,
      plays: _plays,
    ).toResult(sessionId: _id(), createdAt: DateTime.now().toUtc());
    setState(() => _result = r);
    final saved = await _record(widget.history, r);
    if (!_closed) setState(() => _saved = saved);
  }

  @override
  Widget build(BuildContext context) {
    final total = _round.melodies.length;
    final result = _result;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              title: widget.title,
              progress: result != null
                  ? 1
                  : (_index + (_marks != null ? 1 : 0)) / total,
              counter: result != null ? null : '${_index + 1}/$total',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: result != null ? _resultView(result) : _question(),
              ),
            ),
            // The main action sits under the scroll, always on screen, on
            // a small phone and with large text too.
            if (result == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: _actions(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _resultView(ExerciseResult r) {
    final total = _round.melodies.length;
    final notes = r.measurements['notesRight'] as int? ?? 0;
    final allNotes = r.measurements['notesTotal'] as int? ?? 0;
    return _RoundResult(
      headline: tr(
        '$total ezgiden ${r.measurements['correct']} tam doğru',
        '${r.measurements['correct']} of $total melodies fully right',
      ),
      detail: tr(
        '${_keyName(_round.key)} · Nota bazında $notes / $allNotes doğru (bilgi; geçmeyi tam ezgi '
            'belirler).',
        '${_keyName(_round.key)} · $notes of $allNotes notes right (for you; whole melodies decide).',
      ),
      clean: widget.isClean(r),
      criterion: tr(
        'Ölçüt (taslak): $total ezgiden en az ${total - 1} tam doğru.',
        'Criterion (draft): at least ${total - 1} of $total melodies '
            'fully right.',
      ),
      saved: _saved,
      onAgain: () => setState(_newRound),
    );
  }

  Widget _question() {
    final marks = _marks;
    final heard = !_listening && _plays[_index] > 0;
    final right = marks != null && marks.right == _melody.length;
    final tonic = _pitchName(_round.key.pitchClass(0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tag(
          tr(
            'EZGİ ${_index + 1}/${_round.melodies.length} · '
                '${_melody.length} NOTA',
            'MELODY ${_index + 1}/${_round.melodies.length} · '
                '${_melody.length} NOTES',
          ),
          color: TC.primary,
        ),
        const SizedBox(height: 10),
        if (_round.key != MelodicDictationKey.cMajor)
          Text(
            _keyName(_round.key),
            key: const Key('dictation_key'),
            style: TT.title,
          ),
        Text(
          _degrees
              ? tr(
                  'Ezgiyi dinle. İlk nota 1. derece ($tonic), yazılı. Kalan '
                      'notaların derecesini sırayla seç.',
                  'Listen. The first note, degree 1 ($tonic), is written. Tap '
                      'the degrees of the other notes in order.',
                )
              : tr(
                  'Ezgiyi dinle. İlk nota $tonic, yazılı. Kalan notaları sırayla '
                      'klavyeden seç.',
                  'Listen. The first note, $tonic, is written. Tap the other '
                      'notes in order.',
                ),
          style: TT.body,
        ),
        const SizedBox(height: 6),
        // 2026-12-09 revision: sing it before writing it. A prompt only:
        // nothing here opens the microphone or records the singing.
        Text(
          tr(
            'Önce ezgiyi kendi sesinle söyle, sonra yaz. Söylediğin '
                'kaydedilmez.',
            'Sing the melody yourself first, then write it. Your singing '
                'is not recorded.',
          ),
          key: const Key('dictation_sing_first'),
          style: TT.small,
        ),
        if (_listenFailed)
          Semantics(
            liveRegion: true,
            child: Text(
              tr(
                'Ezgi tamamlanmadı. Yeniden dene.',
                'Playback did not finish. Try again.',
              ),
              key: const Key('dictation_listen_failed'),
              style: TT.small,
            ),
          ),
        if (widget.level.degreeAnswer) ...[
          const SizedBox(height: 10),
          Segmented<bool>(
            key: const Key('dictation_answer_mode'),
            values: const [false, true],
            selected: _degrees,
            label: (d) =>
                d ? tr('Derece (1–7)', 'Degree (1–7)') : tr('Nota', 'Note'),
            onChanged: (d) => setState(() => _degrees = d),
          ),
        ],
        const SizedBox(height: 14),
        _Slots(
          answer: _answer,
          target: _melody,
          marks: marks,
          onTap: _replay,
          degrees: _degrees,
          keyScale: _round.key,
          pitchName: _pitchName,
        ),
        const SizedBox(height: 14),
        // The feedback line's room is held from the start (an invisible
        // copy of its longest form), so the keys below never jump when it
        // comes.
        Stack(
          children: [
            ExcludeSemantics(
              child: Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Text(
                  tr(
                    '${_melody.length}/${_melody.length} nota doğru · '
                        '${_melody.length} nota eksik. Doğrusu kutuların '
                        'altında.',
                    '${_melody.length} of ${_melody.length} notes right · '
                        '${_melody.length} missing. The melody is under the '
                        'boxes.',
                  ),
                  style: TT.title,
                ),
              ),
            ),
            if (marks != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  right
                      ? tr('Hepsi doğru!', 'All correct!')
                      : tr(
                          '${marks.right}/${_melody.length} nota doğru'
                              '${marks.missing > 0 ? ' · ${marks.missing} nota eksik' : ''}. '
                              'Doğrusu kutuların altında.',
                          '${marks.right} of ${_melody.length} notes right'
                              '${marks.missing > 0 ? ' · ${marks.missing} missing' : ''}. '
                              'The melody is under the boxes.',
                        ),
                  key: const Key('dictation_feedback'),
                  style: TT.title.copyWith(color: right ? TC.green : TC.ink),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_degrees)
          _DegreeAnswer(
            scale: _round.key.scale,
            onTap: marks == null && heard ? _tap : null,
          )
        else
          PianoAnswer(
            key: const Key('dictation_piano'),
            enabled: _round.key.scale.map(_round.key.pitchClass).toSet(),
            correct: null,
            wrong: const {},
            // D4: Do Re Mi on the keys, whatever the app's naming.
            notation: NoteNotation.solfege,
            noteLabel: _pitchName,
            onTap: marks == null && heard
                ? (pc) => _tap(_round.key.offsetFor(pc))
                : null,
          ),
        if (marks == null && _answer.length > 1)
          TextLink(
            tr('Son notayı sil', 'Remove the last note'),
            key: const Key('dictation_undo'),
            onTap: () => setState(_answer.removeLast),
          ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Taslak içerik: ezgiler ve ölçüt eğitimci onayı bekliyor.',
            'Draft content: melodies and criterion await educator review.',
          ),
          style: TT.small.copyWith(fontSize: 11.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Listen and check before the answer, "Sonraki ezgi" after it.
  Widget _actions() {
    final left = _listensLeft;
    final full = _answer.length == _melody.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_marks == null) ...[
          BigButton(
            key: const Key('dictation_listen'),
            label: _listening
                ? tr('Ezgi çalıyor…', 'Playing the melody…')
                : left == null
                ? tr('Ezgiyi dinle', 'Play the melody')
                : tr(
                    'Ezgiyi dinle · $left hak kaldı',
                    'Play the melody · $left left',
                  ),
            icon: Ic.play,
            onPressed: !_audioActive || _listening || left == 0
                ? null
                : _listen,
          ),
          const SizedBox(height: 8),
          SoftButton(
            key: const Key('dictation_check'),
            label: tr('Kontrol et', 'Check'),
            onPressed: full && !_listening && _plays[_index] > 0
                ? _check
                : null,
          ),
        ] else ...[
          BigButton(
            key: const Key('dictation_next'),
            label: _index < _round.melodies.length - 1
                ? tr('Sonraki ezgi', 'Next melody')
                : tr('Sonucu gör', 'See the result'),
            icon: Ic.arrowRight,
            onPressed: _next,
          ),
          // The check button's room stays, so the bar keeps its height and
          // the page above does not move when the answer is checked. A wrong
          // answer uses that room to compare the two melodies.
          const SizedBox(height: 8),
          Stack(
            alignment: Alignment.center,
            children: [
              HeldRoom(
                visible: false,
                child: SoftButton(
                  label: tr('Kontrol et', 'Check'),
                  onPressed: null,
                ),
              ),
              if (_marks!.right != _melody.length)
                CompareButtons(
                  playing: _comparing,
                  written: true,
                  onPlay: (side) => _compare(
                    side,
                    renderMelody(
                      side == CompareSide.chosen ? _answers[_index]! : _melody,
                      key: _round.key,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// A box tapped after checking: the right note, then yours if different.
  void _replay(int slot) {
    if (_listening) return;
    final marks = _marks;
    if (marks == null) {
      if (slot < _answer.length) unawaited(_play(_renderNote(_answer[slot])));
      return;
    }
    final s = marks.slots[slot];
    unawaited(
      _play(
        s.given == null
            ? _renderNote(s.target)
            : renderToneSequence([
                (_hzOfOffset(_round.key, s.target), 0.45),
                (_hzOfOffset(_round.key, s.given!), 0.45),
              ]).encode(),
      ),
    );
  }
}

/// Seviye 8+ degree answer: a tap gives the same offset as the piano key.
class _DegreeAnswer extends StatelessWidget {
  const _DegreeAnswer({required this.onTap, required this.scale});
  final ValueChanged<int>? onTap;
  final List<int> scale;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? 0.5 : 1,
    child: IgnorePointer(
      ignoring: onTap == null,
      child: Wrap(
        key: const Key('dictation_degrees'),
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final (i, pc) in scale.indexed)
            SizedBox(
              width: 44,
              child: OptionChip(
                key: Key('dictation_degree_${i + 1}'),
                label: '${i + 1}',
                selected: false,
                onTap: () => onTap?.call(pc),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Slots extends StatelessWidget {
  const _Slots({
    required this.answer,
    required this.target,
    required this.marks,
    required this.onTap,
    this.degrees = false,
    required this.keyScale,
    required this.pitchName,
  });
  final List<int> answer;
  final List<int> target;
  final DictationAlignment? marks;
  final ValueChanged<int> onTap;

  /// Label the boxes with degree numbers instead of Do Re Mi.
  final bool degrees;
  final MelodicDictationKey keyScale;
  final String Function(int) pitchName;

  @override
  Widget build(BuildContext context) {
    String name(int offset) => degrees
        ? '${keyScale.scale.indexOf(offset) + 1}'
        : pitchName(keyScale.pitchClass(offset));
    final m = marks;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < target.length; i++)
          GestureDetector(
            key: Key('dictation_slot_$i'),
            onTap: () => onTap(i),
            child: Container(
              width: 48,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: m == null
                    ? (i == 0 ? TC.card : Colors.white)
                    : switch (m.slots[i].mark) {
                        DictationMark.right => TC.greenSoft,
                        DictationMark.wrong => const Color(0xFFFDE3E1),
                        DictationMark.missing => TC.card,
                      },
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: m == null
                      ? TC.line
                      : m.slots[i].mark == DictationMark.right
                      ? TC.green
                      : TC.red,
                ),
              ),
              // Every box keeps three rows (lock, note, the right note
              // under a miss), so checking never changes its height.
              child: Column(
                children: [
                  HeldRoom(
                    visible: i == 0 && m == null,
                    child: Icon(Ic.lock, size: 12, color: TC.muted),
                  ),
                  Text(
                    m == null
                        ? (i < answer.length ? name(answer[i]) : '·')
                        : switch (m.slots[i]) {
                            DictationSlot(mark: DictationMark.right) => name(
                              target[i],
                            ),
                            DictationSlot(given: final g?) => name(g),
                            _ => '—',
                          },
                    style: TT.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  HeldRoom(
                    visible:
                        m != null && m.slots[i].mark != DictationMark.right,
                    child: Text(
                      name(target[i]),
                      style: TT.small.copyWith(color: TC.green),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---- Rhythm dictation ----

/// The measure as sound: four count-in clicks (high, short), then the
/// notes held for their length, so rests and long notes can be heard.
List<int> renderRhythmMeasure(List<RhythmBox> measure) {
  final beat = rhythmDictationBeatSeconds;
  final notes = measureNotes(measure);
  final tones = <(double, double)>[];
  final gaps = <double>[];
  for (var i = 0; i < 4; i++) {
    tones.add((1046.5, 0.06));
    gaps.add(beat - 0.06);
  }
  for (final (i, (start, length)) in notes.indexed) {
    final d = length * beat * 0.85;
    final next = i + 1 < notes.length ? notes[i + 1].$1 : null;
    tones.add((523.25, d));
    gaps.add(next == null ? 0.3 : (next - start) * beat - d);
  }
  return renderToneSequence(tones, gapsAfter: gaps).encode();
}

String rhythmBoxLabel(RhythmBox b) => switch (b) {
  RhythmBox.quarter => tr('Dörtlük', 'Quarter'),
  RhythmBox.twoEighths => tr('İki sekizlik', 'Two eighths'),
  RhythmBox.half => tr('İkilik', 'Half'),
  RhythmBox.quarterRest => tr('Dörtlük sus', 'Quarter rest'),
  RhythmBox.dottedQuarterEighth => tr(
    'Noktalı dörtlük + sekizlik',
    'Dotted quarter + eighth',
  ),
  RhythmBox.syncopation => tr('Senkop', 'Syncopation'),
};

/// A measure drawn as a four-beat strip: beat lines, a block per note from
/// its start for its length; rests stay empty.
class RhythmStrip extends StatelessWidget {
  const RhythmStrip(this.boxes, {super.key, this.color, this.height = 30});
  final List<RhythmBox> boxes;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: CustomPaint(
      painter: _StripPainter(measureNotes(boxes), color ?? TC.block, TC.line),
      size: Size.infinite,
    ),
  );
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.notes, this.color, this.line);
  final List<(double, double)> notes;
  final Color color, line;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / rhythmMeasureBeats;
    final pen = Paint()
      ..color = line
      ..strokeWidth = 1.5;
    for (var b = 0; b <= rhythmMeasureBeats; b++) {
      canvas.drawLine(Offset(b * w, 0), Offset(b * w, size.height), pen);
    }
    final fill = Paint()..color = color;
    for (final (start, length) in notes) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            start * w + 1.5,
            size.height * 0.1,
            length * w - 3,
            size.height * 0.8,
          ),
          const Radius.circular(7),
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.color != color || old.line != line || !listEquals(old.notes, notes);
}

/// B1: pick the measure from three strips. B2–B3: build it from boxes.
class RhythmDictationPage extends StatefulWidget {
  const RhythmDictationPage({
    super.key,
    required this.level,
    required this.title,
    required this.player,
    required this.isClean,
    this.history,
    this.random,
    this.ownsPlayer = false,
  });
  final RhythmDictationLevel level;
  final String title;
  final ReferenceClipPlayer player;

  /// An owned player is closed on exit; a borrowed one is only stopped.
  final bool ownsPlayer;
  final ResultHistoryRepository? history;
  final bool Function(ExerciseResult) isClean;
  final Random? random;

  @override
  State<RhythmDictationPage> createState() => _RhythmDictationPageState();
}

class _RhythmDictationPageState extends State<RhythmDictationPage>
    with WidgetsBindingObserver, _DictationPlayback<RhythmDictationPage> {
  late final Random _rng = widget.random ?? Random();
  late RhythmDictationRound _round;
  late List<List<RhythmBox>?> _answers;
  late List<int> _plays;
  int _index = 0;
  final List<RhythmBox> _built = [];
  bool _answered = false;
  ExerciseResult? _result;
  bool _saved = true;
  bool _closed = false;
  @override
  ReferenceClipPlayer get _clipPlayer => widget.player;
  @override
  bool get _ownsClipPlayer => widget.ownsPlayer;

  bool get _build => widget.level.mode == RhythmDictationMode.build;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _round = RhythmDictationRound.generate(widget.level, _rng);
    _answers = List.filled(_round.items.length, null);
    _plays = List.filled(_round.items.length, 0);
    _index = 0;
    _built.clear();
    _answered = false;
    _result = null;
    _saved = true;
    _listenFailed = false;
  }

  @override
  void dispose() {
    _closed = true;
    _page.dispose();
    super.dispose();
  }

  RhythmDictationItem get _item => _round.items[_index];

  Future<void> _listen() => _listenTo(
    () => renderRhythmMeasure(_item.measure),
    () => _plays[_index]++,
  );

  void _answer(List<RhythmBox> measure) {
    if (_listening || _plays[_index] == 0 || _answered) return;
    setState(() {
      _answers[_index] = List.of(measure);
      _answered = true;
    });
  }

  Future<void> _next() async {
    _cutComparison();
    if (_listening) return;
    if (_index < _round.items.length - 1) {
      setState(() {
        _index++;
        _built.clear();
        _answered = false;
        _listenFailed = false;
      });
      if (_page.hasClients) _page.jumpTo(0);
      return;
    }
    final r = RhythmDictationOutcome(
      round: _round,
      answers: _answers,
      plays: _plays,
    ).toResult(sessionId: _id(), createdAt: DateTime.now().toUtc());
    setState(() => _result = r);
    final saved = await _record(widget.history, r);
    if (!_closed) setState(() => _saved = saved);
  }

  final _page = ScrollController();

  bool get _heard => _plays[_index] > 0;
  bool get _right => sameRhythm(_answers[_index]!, _item.measure);

  void _start() {
    unawaited(_listen());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_answered) showUnderStage(context, _page);
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _round.items.length;
    final result = _result;
    return ExercisePage(
      tone: StageTone.rhythm,
      header: ExerciseHeader(
        title: widget.title,
        category: tr('Kulak eğitimi, ritim', 'Ear training, rhythm'),
        progress: result != null ? 1 : (_index + (_answered ? 1 : 0)) / total,
        counter: result != null ? null : '${_index + 1}/$total',
      ),
      body: result != null
          ? SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: _RoundResult(
                headline: tr(
                  '$total ölçüden ${result.measurements['correct']} doğru',
                  '${result.measurements['correct']} of $total measures right',
                ),
                clean: widget.isClean(result),
                criterion: tr(
                  'Ölçüt (taslak): $total sorudan en az ${total - 1} doğru.',
                  'Criterion (draft): at least ${total - 1} of $total right.',
                ),
                saved: _saved,
                onAgain: () => setState(_newRound),
              ),
            )
          // A Builder: the band's height is measured with the text style in
          // effect under the Scaffold.
          : Builder(
              builder: (context) => StagePage(
                controller: _page,
                stage: _stage(context),
                below: [
                  const SizedBox(height: 10),
                  if (_build) ..._buildArea() else ..._chooseArea(),
                ],
              ),
            ),
      pinned: [
        if (result == null)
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
    final listen = !_audioActive || _listening ? null : _start;
    if (!_answered && !(_build && _heard)) {
      return BigButton(
        key: const Key('rhythm_dictation_listen'),
        label: _listening
            ? tr('Çalıyor…', 'Playing…')
            : _heard
            ? tr('Tekrar dinle', 'Listen again')
            : tr('Dinle', 'Listen'),
        icon: Ic.volume2,
        color: _heard ? TC.card : null,
        onPressed: listen,
      );
    }
    return Row(
      children: [
        ListenAgainButton(
          key: const Key('rhythm_dictation_listen'),
          label: tr('Yeniden dinle', 'Hear it again'),
          onPressed: listen,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _answered
              ? BigButton(
                  key: const Key('rhythm_dictation_next'),
                  label: _index < _round.items.length - 1
                      ? tr('Sonraki', 'Next')
                      : tr('Sonucu gör', 'See the result'),
                  icon: Ic.arrowRight,
                  onPressed: _listening && _comparing == null ? null : _next,
                )
              : BigButton(
                  key: const Key('rhythm_dictation_check'),
                  label: tr('Kontrol et', 'Check'),
                  onPressed:
                      !_listening && measureBeats(_built) == rhythmMeasureBeats
                      ? () {
                          _answer(_built);
                          // The boxes are gone; the result is on the stage.
                          showStage(context, _page);
                        }
                      : null,
                ),
        ),
      ],
    );
  }

  Widget _stage(BuildContext context) {
    final question = _build
        ? tr('Dinle, sonra ölçüyü kur', 'Listen, then build the measure')
        : tr('Dinle, sonra çalanı bul', 'Listen, then find it');
    final legend = tr(
      'Geniş jöle uzun nota, boşluk sus demek.',
      'A wide jelly is a long note, a gap is a rest.',
    );
    final clicks = tr(
      'Dört tıktan sonra bir ölçü çalar.',
      'After four clicks one measure plays.',
    );
    final failed = tr(
      'Ritim tamamlanmadı. Yeniden dene.',
      'Playback did not finish. Try again.',
    );
    final compact = MediaQuery.sizeOf(context).height < 720;
    final (line, key) = _listenFailed
        ? (failed, 'rhythm_dictation_listen_failed')
        : _answered
        ? (legend, 'rhythm_dictation_line')
        : (clicks, 'rhythm_dictation_line');
    final width = MediaQuery.sizeOf(context).width - 2 * 16 - 2 * 12;
    return JellyStage(
      title: !_answered
          ? question
          : _right
          ? tr('Doğru!', 'Right!')
          : _build
          ? tr('Doğrusu bu', 'This was it')
          : tr(
              'Çalan ${_letter(_item.answerIndex)} idi',
              'It was ${_letter(_item.answerIndex)}',
            ),
      titleKey: Key(
        _answered ? 'rhythm_dictation_feedback' : 'rhythm_dictation_question',
      ),
      titleRoom: [question],
      titleSize: compact ? 21 : 25,
      text: line,
      textKey: Key(key),
      textRoom: [legend, clicks, failed],
      minScene: compact ? 108 : 170,
      scene: _scene(),
      band: Stack(
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            width: double.infinity,
            height: CompareButtons.heightFor(context, width),
          ),
          if (_answered && !_right)
            CompareButtons(
              width: width,
              playing: _comparing,
              written: _build,
              onPlay: (side) => _compare(
                side,
                renderRhythmMeasure(
                  side == CompareSide.chosen
                      ? _answers[_index]!
                      : _item.measure,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// One closed jelly until the answer, so the rhythm is only in the sound;
  /// then the measure on its time axis, rests left empty.
  Widget _scene() {
    final beat = rhythmDictationBeatSeconds * 1000;
    if (!_answered) {
      return ExcludeSemantics(
        child: JellyScene(
          onsetsMs: const [0],
          lastBeatMs: beat,
          mode: _sounding ? JellyMode.listening : JellyMode.idle,
          started: _sounding,
          hidden: true,
          bandHeight: 12,
        ),
      );
    }
    final shown = _comparing == CompareSide.chosen
        ? _answers[_index]!
        : _item.measure;
    final notes = measureNotes(shown);
    return JellyScene(
      label: _spoken(shown),
      onsetsMs: [for (final (start, _) in notes) (start * beat).round()],
      lengthsMs: [for (final (_, length) in notes) length * beat],
      lastBeatMs: notes.isEmpty
          ? beat
          : (rhythmMeasureBeats - notes.last.$1) * beat,
      leadInMs: (4 * beat).round(),
      mode: _sounding ? JellyMode.listening : JellyMode.finished,
      started: _sounding,
      passed: _right,
      bandHeight: 12,
    );
  }

  static String _letter(int i) => String.fromCharCode(65 + i);
  static String _spoken(List<RhythmBox> measure) =>
      measure.map(rhythmBoxLabel).join(', ');

  List<Widget> _chooseArea() => [
    for (final (i, o) in _item.options.indexed)
      Padding(
        padding: EdgeInsets.only(bottom: i + 1 < _item.options.length ? 8 : 0),
        child: _option(i, o),
      ),
  ];

  Widget _option(int i, List<RhythmBox> o) {
    final right = _answered && i == _item.answerIndex;
    final wrong = _answered && !right && sameRhythm(o, _answers[_index]!);
    final open = _heard && !_listening && !_answered;
    final ink = right
        ? TC.green
        : wrong
        ? TC.coralDeep
        : null;
    void pick() {
      tapHaptic(context);
      _answer(o);
    }

    return Semantics(
      container: true,
      button: true,
      enabled: open,
      selected: right || wrong,
      label: '${_letter(i)}. ${_spoken(o)}',
      onTap: open ? pick : null,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('rhythm_dictation_option_$i'),
        onTap: open ? pick : null,
        child: AppCard(
          lift: false,
          color: right
              ? TC.greenSoft
              : wrong
              ? TC.coralSoft
              : TC.card,
          border:
              ink ??
              (open ? StageTone.rhythm.of(dark: TC.isDark).ink : TC.line),
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                // The letter keeps its room, so nothing moves with large text.
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    HeldRoom(
                      visible: ink == null,
                      child: Text(_letter(i), style: TT.title),
                    ),
                    if (ink != null)
                      Icon(right ? Ic.circleCheck : Ic.circleX, color: ink),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: RhythmStrip(o)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildArea() {
    final open = _heard && !_listening && !_answered;
    return [
      AppCard(
        lift: false,
        border: !_answered
            ? TC.line
            : _right
            ? TC.green
            : TC.coralDeep,
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: _built.isEmpty
            ? SizedBox(
                height: 30,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tr('Ölçü boş', 'The measure is empty'),
                    style: TT.small,
                  ),
                ),
              )
            : Semantics(
                label: _spoken(_built),
                child: RhythmStrip(
                  _built,
                  key: const Key('rhythm_dictation_built'),
                ),
              ),
      ),
      const SizedBox(height: 10),
      // Its room stays after the answer, so the stage keeps its size.
      HeldRoom(
        visible: !_answered,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                for (final b in widget.level.boxes)
                  ActionChip(
                    key: Key('rhythm_box_${b.name}'),
                    // With very large text a long name takes a second line.
                    label: Text(
                      rhythmBoxLabel(b),
                      softWrap: true,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                    ),
                    onPressed: open && boxFits(_built, b)
                        ? () => setState(() => _built.add(b))
                        : null,
                  ),
              ],
            ),
            HeldRoom(
              visible: _built.isNotEmpty,
              child: TextLink(
                tr('Son kutuyu sil', 'Remove the last box'),
                key: const Key('rhythm_dictation_undo'),
                onTap: () => setState(_built.removeLast),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
