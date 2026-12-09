import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../application/result_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/perception/melodic_dictation.dart';
import '../../domain/perception/rhythm_dictation.dart';
import '../../infrastructure/audio/click_track.dart';
import '../domain/music.dart';
import '../quiz/quiz_view.dart' show PianoAnswer;
import '../ui/kit.dart';

// Seviye 6+ dictation pages (design doc 2026-12-04 §4). Tap answers only:
// nothing here opens the microphone. A finished round is one result in the
// history; leaving early records nothing. Never a level-check part (D3).

String _id() =>
    '${DateTime.now().microsecondsSinceEpoch}-'
    '${Random.secure().nextInt(1 << 32).toRadixString(16)}';

double _hzOfPc(int pc) =>
    440 * pow(2, (melodicDictationTonic + pc - 69) / 12).toDouble();

/// The melody as sound: 0.55 s notes with short gaps.
List<int> renderMelody(List<int> pcs) => renderToneSequence([
  for (final pc in pcs) (_hzOfPc(pc), 0.55),
], gapsAfter: List.filled(pcs.length, 0.15)).encode();

List<int> _renderNote(int pc) =>
    renderToneSequence([(_hzOfPc(pc), 0.45)]).encode();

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

/// Four short melodies from Do; the first note is written and locked. Keys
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
  });
  final MelodicDictationLevel level;
  final String title;
  final ReferenceClipPlayer player;
  final ResultHistoryRepository? history;
  final bool Function(ExerciseResult) isClean;
  final Random? random;

  @override
  State<MelodicDictationPage> createState() => _MelodicDictationPageState();
}

class _MelodicDictationPageState extends State<MelodicDictationPage> {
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
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(widget.player.stop().catchError((_) {}));
    super.dispose();
  }

  List<int> get _melody => _round.melodies[_index];
  int? get _listensLeft => widget.level.maxListens == null
      ? null
      : widget.level.maxListens! - _plays[_index];

  Future<void> _play(List<int> wav) async {
    try {
      await widget.player.playWav(wav);
    } catch (_) {}
  }

  void _listen() {
    if (_listensLeft == 0) return;
    setState(() => _plays[_index]++);
    unawaited(_play(renderMelody(_melody)));
  }

  void _tap(int pc) {
    if (_marks != null || _answer.length >= _melody.length) return;
    setState(() => _answer.add(pc));
    unawaited(_play(_renderNote(pc)));
  }

  void _check() => setState(() {
    _answers[_index] = List.of(_answer);
    _marks = alignDictation(_answer, _melody);
  });

  Future<void> _next() async {
    if (_index < _round.melodies.length - 1) {
      setState(() {
        _index++;
        _answer
          ..clear()
          ..add(0);
        _marks = null;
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
        'Nota bazında $notes / $allNotes doğru (bilgi; geçmeyi tam ezgi '
            'belirler).',
        '$notes of $allNotes notes right (for you; whole melodies decide).',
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
    final left = _listensLeft;
    final heard = _plays[_index] > 0;
    final full = _answer.length == _melody.length;
    final right = marks != null && marks.right == _melody.length;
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
        Text(
          _degrees
              ? tr(
                  'Ezgiyi dinle. İlk nota 1. derece (Do), yazılı. Kalan '
                      'notaların derecesini sırayla seç.',
                  'Listen. The first note, degree 1 (Do), is written. Tap '
                      'the degrees of the other notes in order.',
                )
              : tr(
                  'Ezgiyi dinle. İlk nota Do, yazılı. Kalan notaları sırayla '
                      'klavyeden seç.',
                  'Listen. The first note, Do, is written. Tap the other '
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
        ),
        const SizedBox(height: 14),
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
        const SizedBox(height: 10),
        if (_degrees)
          _DegreeAnswer(onTap: marks == null && heard ? _tap : null)
        else
          PianoAnswer(
            key: const Key('dictation_piano'),
            enabled: {for (final p in PitchClass.whiteKeys) p},
            correct: null,
            wrong: const {},
            // D4: Do Re Mi on the keys, whatever the app's naming.
            notation: NoteNotation.solfege,
            onTap: marks == null && heard ? _tap : null,
          ),
        const SizedBox(height: 14),
        if (marks == null) ...[
          BigButton(
            key: const Key('dictation_listen'),
            label: left == null
                ? tr('Ezgiyi dinle', 'Play the melody')
                : tr(
                    'Ezgiyi dinle · $left hak kaldı',
                    'Play the melody · $left left',
                  ),
            icon: Ic.play,
            onPressed: left == 0 ? null : _listen,
          ),
          const SizedBox(height: 8),
          SoftButton(
            key: const Key('dictation_check'),
            label: tr('Kontrol et', 'Check'),
            onPressed: full ? _check : null,
          ),
          if (_answer.length > 1)
            TextLink(
              tr('Son notayı sil', 'Remove the last note'),
              key: const Key('dictation_undo'),
              onTap: () => setState(_answer.removeLast),
            ),
        ] else
          BigButton(
            key: const Key('dictation_next'),
            label: _index < _round.melodies.length - 1
                ? tr('Sonraki ezgi', 'Next melody')
                : tr('Sonucu gör', 'See the result'),
            icon: Ic.arrowRight,
            onPressed: _next,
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

  /// A box tapped after checking: the right note, then yours if different.
  void _replay(int slot) {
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
                (_hzOfPc(s.target), 0.45),
                (_hzOfPc(s.given!), 0.45),
              ]).encode(),
      ),
    );
  }
}

/// Seviye 8+ degree answer: seven buttons, 1 to 7 of Do major. A tap gives
/// the same pitch class as the key would, so the scoring is unchanged.
class _DegreeAnswer extends StatelessWidget {
  const _DegreeAnswer({required this.onTap});
  final ValueChanged<int>? onTap;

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
          for (final (i, pc) in melodicDictationMajor.indexed)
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
  });
  final List<int> answer;
  final List<int> target;
  final DictationAlignment? marks;
  final ValueChanged<int> onTap;

  /// Label the boxes with degree numbers instead of Do Re Mi.
  final bool degrees;

  @override
  Widget build(BuildContext context) {
    String name(int pc) => degrees
        ? '${melodicDictationMajor.indexOf(pc) + 1}'
        : PitchClass.name(pc, NoteNotation.solfege);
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
              child: Column(
                children: [
                  if (i == 0 && m == null)
                    Icon(Ic.lock, size: 12, color: TC.muted),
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
                  if (m != null && m.slots[i].mark != DictationMark.right)
                    Text(
                      name(target[i]),
                      style: TT.small.copyWith(color: TC.green),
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

/// A measure drawn as a four-beat strip: beat lines, a bar per note from
/// its start for its length; rests stay empty.
class RhythmStrip extends StatelessWidget {
  const RhythmStrip(this.boxes, {super.key, this.color, this.height = 36});
  final List<RhythmBox> boxes;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: CustomPaint(
      painter: _StripPainter(measureNotes(boxes), color ?? TC.primary),
      size: Size.infinite,
    ),
  );
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.notes, this.color);
  final List<(double, double)> notes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / rhythmMeasureBeats;
    final line = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 1;
    for (var b = 0; b <= rhythmMeasureBeats; b++) {
      canvas.drawLine(Offset(b * w, 0), Offset(b * w, size.height), line);
    }
    final fill = Paint()..color = color;
    for (final (start, length) in notes) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          start * w + 2,
          size.height * 0.3,
          length * w - 4,
          size.height * 0.4,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(r, fill);
      canvas.drawCircle(
        Offset(start * w + 6, size.height / 2),
        size.height * 0.22,
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.color != color || !listEquals(old.notes, notes);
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
  });
  final RhythmDictationLevel level;
  final String title;
  final ReferenceClipPlayer player;
  final ResultHistoryRepository? history;
  final bool Function(ExerciseResult) isClean;
  final Random? random;

  @override
  State<RhythmDictationPage> createState() => _RhythmDictationPageState();
}

class _RhythmDictationPageState extends State<RhythmDictationPage> {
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
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(widget.player.stop().catchError((_) {}));
    super.dispose();
  }

  RhythmDictationItem get _item => _round.items[_index];

  void _listen() {
    setState(() => _plays[_index]++);
    unawaited(() async {
      try {
        await widget.player.playWav(renderRhythmMeasure(_item.measure));
      } catch (_) {}
    }());
  }

  void _answer(List<RhythmBox> measure) => setState(() {
    _answers[_index] = List.of(measure);
    _answered = true;
  });

  Future<void> _next() async {
    if (_index < _round.items.length - 1) {
      setState(() {
        _index++;
        _built.clear();
        _answered = false;
      });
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

  @override
  Widget build(BuildContext context) {
    final total = _round.items.length;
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
                  : (_index + (_answered ? 1 : 0)) / total,
              counter: result != null ? null : '${_index + 1}/$total',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: result != null
                    ? _RoundResult(
                        headline: tr(
                          '$total ölçüden ${result.measurements['correct']} '
                              'doğru',
                          '${result.measurements['correct']} of $total '
                              'measures right',
                        ),
                        clean: widget.isClean(result),
                        criterion: tr(
                          'Ölçüt (taslak): $total sorudan en az '
                              '${total - 1} doğru.',
                          'Criterion (draft): at least ${total - 1} of '
                              '$total right.',
                        ),
                        saved: _saved,
                        onAgain: () => setState(_newRound),
                      )
                    : _question(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _question() {
    final heard = _plays[_index] > 0;
    final given = _answers[_index];
    final right = given != null && sameRhythm(given, _item.measure);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _build
              ? tr(
                  'Dört tıktan sonra bir ölçü çalar. Kutulardan dokunarak '
                      'aynısını kur.',
                  'After four clicks one measure plays. Build it from the '
                      'boxes.',
                )
              : tr(
                  'Dört tıktan sonra bir ölçü çalar. Hangi çizim?',
                  'After four clicks one measure plays. Which drawing?',
                ),
          style: TT.body,
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const Key('rhythm_dictation_listen'),
          label: tr('Dinle', 'Listen'),
          icon: Ic.play,
          onPressed: _listen,
        ),
        const SizedBox(height: 14),
        if (_build) ..._buildArea(heard) else ..._chooseArea(heard),
        if (_answered) ...[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: Text(
              right
                  ? tr('Doğru!', 'Right!')
                  : tr('Doğrusu bu:', 'This was it:'),
              key: const Key('rhythm_dictation_feedback'),
              style: TT.title.copyWith(color: right ? TC.green : TC.coralDeep),
            ),
          ),
          if (!right) ...[
            const SizedBox(height: 6),
            RhythmStrip(_item.measure, color: TC.green),
          ],
          const SizedBox(height: 12),
          BigButton(
            key: const Key('rhythm_dictation_next'),
            label: _index < _round.items.length - 1
                ? tr('Sonraki', 'Next')
                : tr('Sonucu gör', 'See the result'),
            icon: Ic.arrowRight,
            onPressed: _next,
          ),
        ],
      ],
    );
  }

  List<Widget> _chooseArea(bool heard) => [
    for (final (i, o) in _item.options.indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          label: tr('Çizim ${i + 1}', 'Drawing ${i + 1}'),
          child: GestureDetector(
            key: Key('rhythm_dictation_option_$i'),
            onTap: heard && !_answered ? () => _answer(o) : null,
            child: AppCard(
              color: _answered && i == _item.answerIndex
                  ? TC.greenSoft
                  : TC.card,
              child: RhythmStrip(o),
            ),
          ),
        ),
      ),
  ];

  List<Widget> _buildArea(bool heard) => [
    AppCard(
      child: _built.isEmpty
          ? SizedBox(
              height: 36,
              child: Center(
                child: Text(
                  tr('Ölçü boş', 'The measure is empty'),
                  style: TT.small,
                ),
              ),
            )
          : RhythmStrip(_built, key: const Key('rhythm_dictation_built')),
    ),
    const SizedBox(height: 10),
    if (!_answered) ...[
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final b in widget.level.boxes)
            ActionChip(
              key: Key('rhythm_box_${b.name}'),
              label: Text(rhythmBoxLabel(b)),
              onPressed: heard && boxFits(_built, b)
                  ? () => setState(() => _built.add(b))
                  : null,
            ),
        ],
      ),
      const SizedBox(height: 10),
      SoftButton(
        key: const Key('rhythm_dictation_check'),
        label: tr('Kontrol et', 'Check'),
        onPressed: measureBeats(_built) == rhythmMeasureBeats
            ? () => _answer(_built)
            : null,
      ),
      if (_built.isNotEmpty)
        TextLink(
          tr('Son kutuyu sil', 'Remove the last box'),
          key: const Key('rhythm_dictation_undo'),
          onTap: () => setState(_built.removeLast),
        ),
    ],
  ];
}
