import 'dart:math';

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../domain/lang.dart';
import '../../domain/perception/melodic_dictation.dart';
import '../ui/bead_scene.dart';
import '../ui/exercise_page.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/shrink_or_scroll.dart';
import 'compare_buttons.dart';

/// The melodic dictation's one look (TEMA-01), for the programme's round and
/// the choir's ladder: the notes are strung as beads, and once checked the
/// string takes the melody's shape.
///
/// It draws what it is told. Playing, writing, checking and saving stay with
/// the two screens, which differ in all four.
class DictationBoard extends StatefulWidget {
  const DictationBoard({
    super.key,
    required this.header,
    required this.hint,
    required this.target,
    required this.answer,
    required this.marks,
    required this.nameOf,
    required this.keyboard,
    required this.heard,
    required this.listening,
    required this.canListen,
    required this.sound,
    required this.comparing,
    required this.failed,
    required this.onListen,
    required this.onCheck,
    required this.onNext,
    required this.nextLabel,
    required this.onCompare,
    required this.onBead,
    this.onUndo,
    this.onRetry,
    this.given = 0,
    this.modes,
    this.hintKey,
    this.listenKey,
    this.resultKey,
    this.failedKey,
  });
  final Widget header;

  /// The one line under the question, until the answer is checked.
  final String hint;

  /// Semitones above the tonic: the melody, and what the learner wrote.
  final List<int> target, answer;

  /// Null until the answer is checked.
  final DictationAlignment? marks;
  final String Function(int offset) nameOf;

  /// The piano or the degrees.
  final Widget keyboard;

  /// Chooses between them.
  final Widget? modes;

  /// A listen was completed, so notes can be written.
  final bool heard;

  /// A melody was asked for and has not ended.
  final bool listening;
  final bool canListen;

  /// Changes with every melody that starts; null while none sounds.
  final int? sound;
  final CompareSide? comparing;
  final bool failed;

  /// How many first notes were written for the learner.
  final int given;
  final VoidCallback onListen, onCheck, onNext;
  final String nextLabel;
  final ValueChanged<CompareSide> onCompare;
  final ValueChanged<int> onBead;

  /// Null: nothing to take back; no second try.
  final VoidCallback? onUndo, onRetry;
  final Key? hintKey, listenKey, resultKey, failedKey;

  /// Both screens play a note every 0.7 seconds.
  static const noteSeconds = 0.7;

  @override
  State<DictationBoard> createState() => _DictationBoardState();
}

class _DictationBoardState extends State<DictationBoard> {
  final _page = ScrollController();

  /// One row up to seven notes on the narrowest phone; a bead here is only
  /// heard again, the answer is given on the keys.
  static const _cell = 38.0;

  bool get _checked => widget.marks != null;
  bool get _right => widget.marks?.right == widget.target.length;

  @override
  void didUpdateWidget(DictationBoard old) {
    super.didUpdateWidget(old);
    final checked = (old.marks == null) != (widget.marks == null);
    final started = widget.listening && !old.listening && !_checked;
    if (!checked && !started) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // On a small screen: the keys while the melody plays, the result (or
      // the next question) when it changes.
      if (checked) {
        showStage(context, _page);
      } else {
        showUnderStage(context, _page);
      }
    });
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExercisePage(
    tone: StageTone.writing,
    header: widget.header,
    // A Builder: heights are measured with the text style in effect under
    // the Scaffold.
    body: Builder(
      builder: (context) => StagePage(
        controller: _page,
        stage: _stage(context),
        below: [
          const SizedBox(height: 10),
          if (widget.modes case final modes?) ...[
            modes,
            const SizedBox(height: 10),
          ],
          widget.keyboard,
          if (widget.onRetry != null)
            HeldRoom(
              visible: _checked && !_right,
              child: TextLink(
                tr('Bu ezgiyi tekrar dene', 'Try this melody again'),
                key: const Key('dictation_retry'),
                onTap: widget.onRetry!,
              ),
            ),
        ],
      ),
    ),
    pinned: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
        child: _actions(),
      ),
    ],
  );

  /// The one main button; once there is something else to press, listening
  /// moves to the square beside it.
  Widget _actions() {
    final listen = widget.canListen && !widget.listening
        ? widget.onListen
        : null;
    if (!_checked && !widget.heard) {
      return BigButton(
        key: widget.listenKey,
        label: widget.listening
            ? tr('Çalıyor…', 'Playing…')
            : tr('Dinle', 'Listen'),
        icon: Ic.volume2,
        onPressed: listen,
      );
    }
    return Row(
      children: [
        ListenAgainButton(
          key: widget.listenKey,
          label: tr('Yeniden dinle', 'Hear it again'),
          onPressed: _checked
              ? () => widget.onCompare(CompareSide.correct)
              : listen,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _checked
              ? BigButton(
                  key: const Key('dictation_next'),
                  label: widget.nextLabel,
                  icon: Ic.arrowRight,
                  onPressed: widget.onNext,
                )
              : BigButton(
                  key: const Key('dictation_check'),
                  label: tr('Kontrol et', 'Check'),
                  onPressed:
                      !widget.listening &&
                          widget.answer.length == widget.target.length
                      ? widget.onCheck
                      : null,
                ),
        ),
      ],
    );
  }

  Widget _stage(BuildContext context) {
    final n = widget.target.length;
    final marks = widget.marks;
    final question = tr('Dinle, notaları ipe diz', 'Listen, string the notes');
    String told(int right) => right == n
        ? tr('Hepsi doğru!', 'All correct!')
        : tr('$right/$n nota doğru', '$right of $n notes right');
    String under(int missing) => [
      if (missing > 0) tr('$missing nota eksik.', '$missing missing.'),
      tr(
        'Boncuklar doğrusu, altta senin yazdığın.',
        'Beads: the melody. Below: what you wrote.',
      ),
    ].join(' ');
    final shape = tr('İp, ezginin şekli.', 'The string is its shape.');
    final failed = tr(
      'Ezgi tamamlanmadı. Yeniden dene.',
      'Playback did not finish. Try again.',
    );
    final (line, key) = marks != null
        ? (_right ? shape : under(marks.missing), null)
        : widget.failed
        ? (failed, widget.failedKey)
        : (widget.hint, widget.hintKey);
    final titles = [question, told(n), told(0)];
    final hold = !largeText(context);
    final width = MediaQuery.sizeOf(context).width - 2 * 16;
    return JellyStage(
      title: marks == null ? question : told(marks.right),
      titleKey: marks == null ? null : widget.resultKey,
      titleRoom: hold ? titles : const [],
      titleSize: stageTitleSize(context, titles),
      text: line,
      textKey: key,
      textRoom: hold ? [widget.hint, failed, under(n > 3 ? 1 : 0)] : const [],
      minScene: max(
        compactStage(context) ? 108 : 150,
        BeadScene.heightFor(width, n, cell: _cell),
      ),
      scene: BeadScene(
        beads: _beads(),
        shaped: marks != null,
        cell: _cell,
        onsets: [for (var i = 0; i < n; i++) i * DictationBoard.noteSeconds],
        sound: widget.sound,
        onTap: widget.listening ? null : widget.onBead,
        keyOf: (i) => Key('dictation_slot_$i'),
      ),
      band: _band(context, width - 2 * 12),
    );
  }

  /// Taking the last note back, then the two melodies to compare: one place
  /// for both, so nothing moves when the answer is checked.
  Widget _band(BuildContext context, double width) => Stack(
    alignment: Alignment.center,
    children: [
      if (!largeText(context))
        SizedBox(
          width: double.infinity,
          height: CompareButtons.heightFor(context, width),
        ),
      if (!_checked)
        HeldRoom(
          visible: widget.onUndo != null,
          child: BandPill(
            key: widget.onUndo == null ? null : const Key('dictation_undo'),
            label: tr('Son notayı sil', 'Remove the last note'),
            icon: Ic.undo,
            onTap: widget.onUndo,
          ),
        )
      else if (!_right)
        CompareButtons(
          width: width,
          playing: widget.comparing,
          written: true,
          onPlay: widget.onCompare,
        ),
    ],
  );

  List<Bead> _beads() {
    final target = widget.target, answer = widget.answer;
    final marks = widget.marks;
    String at(int i) => tr('${i + 1}. nota', 'Note ${i + 1}');
    if (marks == null) {
      return [
        for (var i = 0; i < target.length; i++)
          if (i < answer.length)
            Bead(
              text: widget.nameOf(answer[i]),
              mood: BeadMood.written,
              spoken:
                  '${at(i)}: ${widget.nameOf(answer[i])}'
                  '${i < widget.given ? tr(', verildi', ', given') : ''}',
            )
          else
            Bead(
              live: false,
              next: i == answer.length && widget.heard && !widget.listening,
              spoken: '${at(i)}: ${tr('boş', 'empty')}',
            ),
      ];
    }
    // One scale for both melodies, so a wrong note stands where it lies.
    final all = [...target, ...answer];
    final low = all.reduce(min), span = all.reduce(max) - low;
    double height(int note) => span == 0 ? 0 : 2 * (note - low) / span - 1;
    if (widget.comparing == CompareSide.chosen) {
      final own = alignDictation(target, answer).slots;
      return [
        for (final (i, note) in answer.indexed)
          Bead(
            text: widget.nameOf(note),
            height: height(note),
            mood: own[i].mark == DictationMark.right
                ? BeadMood.right
                : BeadMood.shifted,
            mark: own[i].mark == DictationMark.right
                ? BeadMark.check
                : BeadMark.cross,
            spoken: tr(
              'Yazdığın ${i + 1}. nota: ${widget.nameOf(note)}',
              'Your note ${i + 1}: ${widget.nameOf(note)}',
            ),
          ),
      ];
    }
    return [
      for (final (i, slot) in marks.slots.indexed)
        () {
          final name = widget.nameOf(slot.target);
          final given = switch (slot.given) {
            final g? => widget.nameOf(g),
            null => null,
          };
          return switch (slot.mark) {
            DictationMark.right => Bead(
              text: name,
              height: height(slot.target),
              mood: BeadMood.right,
              mark: BeadMark.check,
              spoken: '${at(i)}: $name, ${tr('doğru', 'right')}',
            ),
            DictationMark.wrong => Bead(
              text: name,
              height: height(slot.target),
              mood: BeadMood.shifted,
              mark: BeadMark.cross,
              under: given ?? '–',
              spoken:
                  '${at(i)}: $name, '
                  '${tr('sen $given yazdın', 'you wrote $given')}',
            ),
            DictationMark.missing => Bead(
              text: name,
              height: height(slot.target),
              mood: BeadMood.missed,
              mark: BeadMark.cross,
              under: '–',
              spoken: '${at(i)}: $name, ${tr('eksik', 'missing')}',
            ),
          };
        }(),
    ];
  }
}
