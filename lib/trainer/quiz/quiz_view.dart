import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

export 'listen_disc.dart';

import '../../app/theme/resonia_theme.dart';
import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../domain/lang.dart';
import '../../domain/turkish_suffix.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../learn/compare_buttons.dart';
import '../ui/answer_tiles.dart';
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/interval_keyboard.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import '../ui/motion.dart';
import '../ui/note_scene.dart';
import '../ui/round_streak.dart';
import '../ui/shrink_or_scroll.dart' show HeldRoom;
import 'quiz.dart';
import 'sound_scene.dart';

enum _Phase { answering, review, done }

/// What the stage plays besides a "which one" option (an int, its place).
enum _Heard { question, reference, chosen, correct }

/// A lesson's sound to hear before answering: a button on the stage's band.
/// [play] sends it through the page's own [StageSound] under the given tag.
typedef QuizExample = ({
  Key key,
  String label,
  void Function(StageSound sound, Object tag) play,
});

/// Resonia question runner on the shared stage (TEMA-01): the question and
/// its lanterns, only the question's own options, one button that says what
/// to do. After a miss the two sounds stand side by side on the stage. First
/// attempts are scored; retries only teach.
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    required this.title,
    required this.questions,
    required this.onFinished,
    this.category,
    this.record = true,
    this.fromReviewCards = false,
    this.timeLimitSeconds,
    this.allowRetry = true,
    this.showCounter = true,
    this.onExit,
    this.forceHints = false,
    this.stopWhen,
    this.lead,
    this.examples,
  });

  /// Shown in the header under the progress (a lesson's ways out).
  final Widget? lead;

  /// Sounds to hear before the answer, per question.
  final List<QuizExample> Function(QuizQuestion question)? examples;

  final String title;

  /// Small words over the [title]; null names the question's skill.
  final String? category;
  final List<QuizQuestion> questions;
  final ValueChanged<QuizSummary> onFinished;

  /// Writes answers into the local practice evidence.
  final bool record;
  final bool fromReviewCards;
  final int? timeLimitSeconds;
  final bool allowRetry;
  final bool showCounter;
  final VoidCallback? onExit;

  /// Lessons always explain a miss, regardless of the hints preference.
  final bool forceHints;

  /// Ends the round early once the answers so far settle the result
  /// (placement gates, PLACE-01). Null = every question is asked.
  final bool Function(List<AnswerRecord> records)? stopWhen;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _index = 0;
  _Phase _phase = _Phase.answering;
  String _status = '';
  final _records = <AnswerRecord>[];
  final List<bool?> _strip = [];
  bool _firstAttempt = true;
  final Set<String> _wrongPicks = {};
  final Set<int> _wrongSounds = {};
  String? _correctPick;
  String? _reviewChoice;
  bool? _yesChoice;
  int? _selectedSound;
  bool _findRevealed = false;

  /// What sounds now. Made once the scope is there.
  StageSound? _sound;
  Object? get _tag => _sound?.tag;
  void _play(SoundSpec spec, Object tag) => _sound?.play(spec, tag);
  SoundSpec _item(String id) => SoundFactory(_rand).item(_q.trainer, id);

  void _onSound() {
    if (_disposed) return;
    setState(() {});
    // While the question sounds, the answers come into view (small screens).
    if (_tag == _Heard.question && _phase == _Phase.answering) {
      _afterFrame(() => showUnderStage(context, _page));
    }
  }

  void _playFindReference() {
    final first = !_findRevealed;
    if (first) setState(() => _findRevealed = true);
    _play(_item(_q.target), _Heard.reference);
    if (first) _afterFrame(() => showUnderStage(context, _page));
  }

  void _afterFrame(VoidCallback run) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && mounted) run();
      });

  Timer? _countdown;
  int? _secondsLeft;
  bool _disposed = false;

  /// First-try right answers in a row on this screen; in memory only, like
  /// the exercise screens (DESIGN-23). Never feeds XP or the daily streak.
  final RoundStreak _streak = RoundStreak();

  /// First-try misses in a row; in memory only, like [_streak].
  int _missRun = 0;

  /// DESIGN-27: from the second first-try miss in a row, a lesson's
  /// "Farkı dinle" card carries the encouraging helper. Lessons only
  /// ([QuizView.forceHints]); gates, placement and free practice stay bare.
  bool get _encourage => widget.forceHints && _missRun >= 2;

  /// True while the current question was just answered right.
  bool get _won => _phase == _Phase.done && _strip[_index] == true;

  QuizQuestion get _q => widget.questions[_index];
  bool get _find => _q.type == QuestionType.find;
  bool get _yesNoType => _q.type == QuestionType.yesNo;
  bool get _answering => _phase == _Phase.answering;

  /// A lesson's "which one" opens after its sound was heard (DESIGN-31).
  bool get _revealed => !_find || !widget.forceHints || _findRevealed;

  static const _tone = StageTone.distance;

  /// The family's text colour, for the sheet outside the page.
  Color get _color => _tone.of(dark: TC.isDark).ink;
  TrainerScope get _scope => TrainerScope.of(context);
  bool get _last => _index == widget.questions.length - 1;

  @override
  void initState() {
    super.initState();
    _strip.addAll(List<bool?>.filled(widget.questions.length, null));
    WidgetsBinding.instance.addPostFrameCallback((_) => _startQuestion());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sound ??= StageSound(TrainerScope.read(context).audio)
      ..addListener(_onSound);
  }

  final _page = ScrollController();

  @override
  void dispose() {
    _disposed = true;
    _countdown?.cancel();
    _sound?.dispose();
    _page.dispose();
    super.dispose();
  }

  void _startQuestion() {
    if (_disposed) return;
    setState(() {
      _phase = _Phase.answering;
      _firstAttempt = true;
      _wrongPicks.clear();
      _wrongSounds.clear();
      _correctPick = null;
      _reviewChoice = null;
      _yesChoice = null;
      _selectedSound = null;
      _findRevealed = false;
      _status = _defaultPrompt;
    });
    if (!_find) _play(_q.sound, _Heard.question);
    _startTimer();
  }

  String get _defaultPrompt => switch (_q.type) {
    QuestionType.identify => _q.trainer.question,
    QuestionType.yesNo => tr('Duyduğun bu mu?', 'Is this what you heard?'),
    QuestionType.find => tr(
      'Hangisi ${_label(_q.target, long: true)}?',
      'Which one is ${_label(_q.target, long: true)}?',
    ),
  };

  /// The right answer in words: the name, or which sound it was.
  String _told(String id) {
    final answer = _find
        ? _soundName(_q.options.indexOf(id))
        : _label(id, long: true);
    return tr('Doğrusu: $answer', 'The answer: $answer');
  }

  String _toldLate(String id) {
    final told = _told(id);
    return tr('Süre doldu. $told', "Time's up. $told");
  }

  static String _soundName(int i) {
    final letter = String.fromCharCode(65 + i);
    return tr('Ses $letter', 'Sound $letter');
  }

  static String get _first =>
      tr('Önce sesi dinle', 'Listen to the sound first');
  static String get _retry => tr('Bir daha dinle', 'Listen once more');
  static String get _spotOn => tr('Tam isabet!', 'Spot on!');
  static String get _foundIt => tr('Doğru!', 'Right!');

  /// Every headline this question can show: their room is held, so nothing
  /// under it moves. For yes/no and "which one" it holds every name of the
  /// skill: the room must not tell which one was played.
  Iterable<String> get _titles {
    final ids = _find
        ? _q.options
        : _yesNoType
        ? (_q.tonal ? const <String>[] : _q.trainer.allItems)
        : _q.options;
    return {
      ..._calls,
      for (final id in ids) ...[
        _told(id),
        if (widget.timeLimitSeconds != null) _toldLate(id),
      ],
    };
  }

  /// The headlines that name no item.
  Iterable<String> get _calls => {
    _defaultPrompt,
    if (_find && widget.forceHints) _first,
    if (!_find && !_yesNoType) _retry,
    _spotOn,
    _foundIt,
  };

  /// "Do'yu dinle" on the reference pill; names that take no clean
  /// Turkish ending ("Büyük 2'li") read "Dinle: Büyük 2'li".
  String get _referenceLabel {
    final name = _label(_q.target, long: true);
    final acc = turkishAccusative(name);
    return tr(acc == null ? 'Dinle: $name' : '$acc dinle', 'Hear $name');
  }

  /// "B'yi seç" once a key is chosen, a nudge before.
  String get _submitLabel {
    final i = _selectedSound;
    if (i == null) return tr('Bir ses seç', 'Pick a sound');
    final letter = String.fromCharCode(65 + i);
    return tr('${turkishAccusative(letter)} seç', 'Choose $letter');
  }

  void _startTimer() {
    _countdown?.cancel();
    final limit = widget.timeLimitSeconds;
    if (limit == null) {
      _secondsLeft = null;
      return;
    }
    _secondsLeft = limit;
    _tick();
  }

  /// Counts down from the current [_secondsLeft]; also resumes after a pause.
  void _tick() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_disposed || _phase != _Phase.answering) return;
      setState(() => _secondsLeft = _secondsLeft! - 1);
      if (_secondsLeft! <= 0) {
        t.cancel();
        _timeout();
      }
    });
  }

  void _timeout() {
    _record(false, null);
    setState(() {
      _status = _toldLate(_q.answer);
      _correctPick = _q.answer;
      _phase = _Phase.done;
    });
    _advanceSoon();
  }

  void _record(bool correct, String? chosen) {
    if (!_firstAttempt) return;
    _firstAttempt = false;
    _records.add(AnswerRecord(_q, correct, chosen: chosen));
    _strip[_index] = correct;
    _streak.record(correct);
    _missRun = correct ? 0 : _missRun + 1;
    if (widget.record) {
      final key = _q.type == QuestionType.yesNo ? _q.target : _q.answer;
      _scope.store.recordAnswer(
        _q.trainer,
        key,
        correct,
        fromReviewCard: widget.fromReviewCards,
      );
    }
  }

  bool get _hintsOn => widget.forceHints || _scope.store.hints;

  void _wrong(String? chosen) {
    final wasFirst = _firstAttempt;
    _record(false, chosen);
    if (chosen != null) _wrongPicks.add(chosen);
    if (_hintsOn && wasFirst) {
      _countdown?.cancel();
      setState(() {
        _phase = _Phase.review;
        _reviewChoice = chosen;
        _correctPick = _q.answer;
        _status = _told(_q.answer);
      });
      // The result and the two sounds stand on the stage.
      _afterFrame(() => showStage(context, _page));
      return;
    }
    if (widget.allowRetry && wasFirst && _q.type == QuestionType.identify) {
      setState(() => _status = _retry);
      return;
    }
    _countdown?.cancel();
    setState(() {
      _status = _told(_q.answer);
      _correctPick = _q.answer;
      _phase = _Phase.done;
    });
    _advanceSoon();
  }

  void _right(String? chosen) {
    final wasFirst = _firstAttempt;
    _record(true, chosen);
    if (!wasFirst && _records.isNotEmpty && !_records.last.correct) {
      // A later try found it: shown on the result card, never scored.
      final last = _records.removeLast();
      _records.add(
        AnswerRecord(
          last.question,
          false,
          chosen: last.chosen,
          recovered: true,
        ),
      );
    }
    _countdown?.cancel();
    setState(() {
      _correctPick = chosen ?? _q.answer;
      _phase = _Phase.done;
      _status = _records.last.correct ? _spotOn : _foundIt;
    });
    _advanceSoon();
  }

  void _advanceSoon() {
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!_disposed) _next();
    });
  }

  void _next() {
    if (_last || (widget.stopWhen?.call(_records) ?? false)) {
      widget.onFinished(QuizSummary(List.of(_records)));
      return;
    }
    setState(() => _index++);
    if (_page.hasClients) _page.jumpTo(0);
    _startQuestion();
  }

  static final _rand = math.Random();

  void _pick(String item) {
    if (_phase != _Phase.answering || _wrongPicks.contains(item)) return;
    item == _q.answer ? _right(item) : _wrong(item);
  }

  void _yesNo(bool yes) {
    if (_phase != _Phase.answering) return;
    setState(() => _yesChoice = yes);
    yes == _q.isMatch ? _right(null) : _wrong(yes ? _q.target : null);
  }

  void _playSound(int i) {
    setState(() => _selectedSound = _wrongSounds.contains(i) ? null : i);
    _play(_q.sounds[i], i);
  }

  void _submitFind() {
    final i = _selectedSound;
    if (i == null || _phase != _Phase.answering) return;
    if (i == _q.correctIndex) {
      _right(_q.options[i]);
    } else {
      _wrongSounds.add(i);
      _selectedSound = null;
      _wrong(_q.options[i]);
    }
  }

  String _label(String id, {bool long = false}) {
    if (_q.tonal) return degreeLabel(int.parse(id));
    final store = _scope.store;
    return itemLabel(
      _q.trainer,
      id,
      notation: store.notation,
      transposition: store.transposition,
      long: long,
    );
  }

  Future<void> _exit() async {
    // The question clock pauses while the learner decides.
    final paused = _countdown?.isActive ?? false;
    _countdown?.cancel();
    final ok = await confirmDialog(
      context,
      title: tr('Pratik bitsin mi?', 'End practice?'),
      message: tr(
        'Bu turdaki cevaplar sonuç olarak sayılmaz.',
        'Answers from this round will not count as results.',
      ),
      cancel: tr('Devam et', 'Keep going'),
      confirm: tr('Oturumu bitir', 'End session'),
    );
    if (!mounted) return;
    if (!ok) {
      if (paused && _phase == _Phase.answering && _secondsLeft != null) _tick();
      return;
    }
    await _scope.audio.stop();
    if (widget.onExit != null) {
      widget.onExit!();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _exit();
    },
    child: Stack(
      children: [
        ExercisePage(
          tone: _tone,
          header: ExerciseHeader(
            title: widget.title,
            category: widget.category ?? _q.trainer.shortTitle,
            progress: (_index + (_answering ? 0 : 1)) / widget.questions.length,
            counter: widget.showCounter
                ? '${_index + 1}/${widget.questions.length}'
                : null,
            trailing: _streak.active
                ? PopIn(
                    key: ValueKey('quiz_streak_${_streak.count}'),
                    child: StreakChip(
                      key: const Key('quiz_streak'),
                      count: _streak.count,
                    ),
                  )
                : null,
            chips: [
              if (widget.lead case final lead?)
                // First only the sound: the ways out keep their room.
                HeldRoom(visible: _revealed, child: lead),
            ],
            onBack: _exit,
          ),
          // A Builder: sizes are measured with the text style in effect
          // under the Scaffold.
          body: Builder(
            builder: (context) => StagePage(
              key: _find ? const Key('quiz_find_scroll') : null,
              controller: _page,
              stage: _stage(context),
              below: [const SizedBox(height: 10), _answers(context)],
            ),
          ),
          pinned: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: _actions(),
            ),
          ],
        ),
        if (_won && !ResoniaMotion.reduced(context))
          Positioned.fill(
            child: SafeArea(
              child: _PlusOne(
                key: ValueKey('quiz_plus_$_index'),
                progress: (_index + 1) / widget.questions.length,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _stage(BuildContext context) {
    final compact = compactStage(context);
    final line = (compact ? TT.small : TT.body).copyWith(color: Colors.white);
    return JellyStage(
      title: _revealed ? _status : _first,
      titleKey: const Key('quiz_status'),
      // Large text scrolls to the result anyway: empty room kept for it
      // would push the question itself off the screen.
      titleRoom: (largeText(context) ? _calls : _titles).toList(),
      titleSize: stageTitleSize(context, _titles),
      // Many examples make a tall band: the question matters more.
      minScene: compact || (widget.examples?.call(_q).length ?? 0) > 4
          ? 98
          : 170,
      details: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // After a miss the right answer is explained here: the room of
            // the longest explanation this question can show is held.
            if (_hintsOn && !largeText(context))
              for (final told in {for (final id in _feelIds) _feel(id)})
                HeldRoom(
                  visible: false,
                  child: RichText(
                    textAlign: TextAlign.center,
                    textScaler: MediaQuery.textScalerOf(context),
                    text: TextSpan(
                      text: told,
                      style: DefaultTextStyle.of(context).style.merge(line),
                    ),
                  ),
                ),
            HeldRoom(visible: _answering && _revealed, child: _asked(line)),
            if (_phase == _Phase.review)
              Text(
                _feel(_q.answer),
                key: const Key('quiz_feel'),
                textAlign: TextAlign.center,
                style: line,
              ),
          ],
        ),
      ),
      scene: _scene(),
      band: _band(context),
    );
  }

  String _feel(String id) => itemFeel(_q.trainer, id);

  /// The items whose explanation can follow; like [_titles], never a list
  /// that gives the played one away.
  Iterable<String> get _feelIds => _find
      ? [_q.target]
      : _yesNoType
      ? _q.trainer.allItems
      : _q.options;

  /// Under the headline until the answer: the named sound, what to do, or
  /// what the names mean.
  Widget _asked(TextStyle line) => switch (_q.type) {
    QuestionType.identify =>
      _explainable
          ? TextButton.icon(
              key: const Key('quiz_names_help'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => _explain(_q.options),
              icon: const Icon(Ic.circleHelp, size: 18),
              label: Text(
                tr('Bu adlar ne demek?', 'What do these names mean?'),
                textAlign: TextAlign.center,
              ),
            )
          : _q.tonal
          ? Text(
              tr(
                'Önce ton çalar, sonra sorulan nota.',
                'The key plays first, then the note.',
              ),
              textAlign: TextAlign.center,
              style: line,
            )
          : const SizedBox.shrink(),
    QuestionType.yesNo => _withHelp(
      Text(
        _label(_q.target, long: true),
        key: const Key('quiz_target'),
        textAlign: TextAlign.center,
        style: TT.h2.copyWith(color: Colors.white, fontSize: 22),
      ),
    ),
    QuestionType.find => _withHelp(
      Text(
        tr(
          'Sesleri dinle ve karşılaştır.',
          'Listen to the sounds and compare.',
        ),
        key: const Key('quiz_find_hint'),
        textAlign: TextAlign.center,
        style: line,
      ),
    ),
  };

  /// [child], with "what does this mean?" beside it where the name has one.
  Widget _withHelp(Widget child) => !_explainable
      ? child
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: child),
            IconButton(
              key: const Key('quiz_what_is'),
              tooltip: tr('Bu ne demek?', 'What does this mean?'),
              color: Colors.white,
              icon: const Icon(Ic.circleHelp, size: 20),
              onPressed: () => _explain([_q.target]),
            ),
          ],
        );

  Widget _scene() {
    final tag = _tag, started = _sound?.started;
    final other = !_answering && tag == _Heard.chosen;
    final mood = _answering
        ? NoteMood.waiting
        : other
        ? NoteMood.chosen
        : _won || (_phase == _Phase.done && _records.last.recovered)
        ? NoteMood.right
        : NoteMood.played;
    if (_find) {
      // The sound to look for hangs alone; the offered ones together.
      if (!_revealed || tag == _Heard.reference) {
        return NoteScene(
          object: NoteObject.lantern,
          count: 1,
          sound: tag == _Heard.reference ? started : null,
          onsets: const [0],
          bandHeight: 26,
        );
      }
      final n = _q.sounds.length;
      final lit = tag is int
          ? tag
          : other
          ? _q.options.indexOf(_reviewChoice ?? '')
          : tag == _Heard.correct
          ? _q.correctIndex
          : null;
      return NoteScene(
        object: NoteObject.lantern,
        count: n,
        // How high each sound is stays unsaid: they are items, not notes.
        heights: _answering ? null : List.filled(n, 0),
        focus: _answering
            ? null
            : other
            ? lit
            : _q.correctIndex,
        names: [for (var i = 0; i < n; i++) String.fromCharCode(65 + i)],
        sound: lit == null ? null : started,
        onsets: [for (var i = 0; i < n; i++) i == lit ? 0 : null],
        mood: mood,
        bandHeight: 26,
      );
    }
    final compared = tag == _Heard.chosen || tag == _Heard.correct;
    return SoundScene(
      kind: _q.trainer,
      spec: compared ? _sound!.spec! : _q.sound,
      shown: _answering
          ? null
          : other
          ? _chosenId
          : _q.answer,
      sound: tag == _Heard.question || compared ? started : null,
      mood: mood,
      ladder: _yesNoType ? [_q.target] : _q.options,
      nameOf: (id) => _label(id).split(' ').first,
      span: _q.trainer == TrainerKind.interval
          ? [
              for (final id in {..._q.options, _q.target, _q.answer})
                Intervals.byId(id).semitones,
            ].reduce(math.max)
          : null,
    );
  }

  /// The other side of the comparison: what was picked, or for yes/no the
  /// sound that was asked about.
  String? get _chosenId => _yesNoType ? _q.target : _reviewChoice;

  /// On the ground the lanterns hang over: the lesson's sounds or the time
  /// until the answer, the two sounds to compare after a miss. The room is
  /// held, so the scene never jumps.
  Widget? _band(BuildContext context) {
    final examples = widget.examples?.call(_q) ?? const <QuizExample>[];
    final reference = widget.forceHints && _yesNoType;
    final limit = widget.timeLimitSeconds;
    if (!_hintsOn && limit == null && examples.isEmpty) return null;
    final width = MediaQuery.sizeOf(context).width - 2 * 16 - 2 * 12;
    final height = CompareButtons.heightFor(context, width, named: true);
    final cheer = _encourage && mascotEnabled(context);
    final chosen = _chosenId;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (_hintsOn && !largeText(context))
          HeldRoom(
            visible: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _caption('A', bare: true),
                SizedBox(width: double.infinity, height: height),
              ],
            ),
          ),
        if (examples.isNotEmpty || reference)
          HeldRoom(
            visible: _answering,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _caption(
                  examples.length > 1
                      ? tr('Örnekler', 'Examples')
                      : tr('Örnek', 'Example'),
                ),
                if (reference)
                  BandPill(
                    key: const Key('quiz_target_play'),
                    label: _referenceLabel,
                    playing: _tag == _Heard.reference,
                    onTap: () {
                      tapHaptic(context);
                      _play(_item(_q.target), _Heard.reference);
                    },
                  ),
                _examples(context, examples, width),
              ],
            ),
          ),
        if (limit != null)
          HeldRoom(
            visible: _answering,
            child: _Clock(left: _secondsLeft ?? limit, limit: limit),
          ),
        if (_phase == _Phase.review)
          Column(
            key: const Key('quiz_review'),
            mainAxisSize: MainAxisSize.min,
            children: [
              _caption(
                cheer
                    ? tr(
                        'Sorun değil, farkı dinle',
                        'No worries, hear the difference',
                      )
                    : tr('Farkı dinle', 'Hear the difference'),
              ),
              SizedBox(
                height: height,
                child: CompareButtons(
                  width: width,
                  named: true,
                  labels: _yesNoType
                      ? (tr('Sorulan', 'Asked'), tr('Duyduğun', 'You heard'))
                      : null,
                  sides: chosen == null || chosen == _q.answer
                      ? const [CompareSide.correct]
                      : CompareSide.values,
                  playing: switch (_tag) {
                    _Heard.chosen => CompareSide.chosen,
                    _Heard.correct => CompareSide.correct,
                    _ => null,
                  },
                  onPlay: (side) => side == CompareSide.chosen
                      ? _play(_item(chosen!), _Heard.chosen)
                      : _play(_item(_q.answer), _Heard.correct),
                  chosenName: chosen == null
                      ? null
                      : _label(chosen, long: true),
                  correctName: _label(_q.answer, long: true),
                ),
              ),
            ],
          ),
        // The bird stands on the band's edge and takes no room of its own.
        if (cheer && _phase == _Phase.review)
          const Positioned(
            right: 0,
            top: -24,
            child: IgnorePointer(
              child: MascotView(
                MascotState.encourage,
                key: Key('quiz_review_cheer'),
                size: 44,
              ),
            ),
          ),
      ],
    );
  }

  /// The lesson's sounds in even columns, as many as their words allow. A
  /// long list drops the play marks to stay two rows high.
  Widget _examples(
    BuildContext context,
    List<QuizExample> examples,
    double width,
  ) {
    const gap = 8.0;
    final n = examples.length, bare = n > 4;
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(TT.small).copyWith(fontWeight: FontWeight.w600);
    final needed =
        wordWidth(context, [for (final e in examples) e.label], style) +
        2 * 6 +
        1 +
        (bare ? 0 : 6 + MediaQuery.textScalerOf(context).scale(14));
    var columns = math.min(n, 6);
    while (columns > 1 && (width - gap * (columns - 1)) / columns < needed) {
      columns--;
    }
    // Nine as five and four, not six and three.
    if (columns > 0) columns = (n / (n / columns).ceil()).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var from = 0; from < n; from += columns) ...[
          if (from > 0) const SizedBox(height: gap),
          Row(
            children: [
              for (var i = from; i < from + columns; i++) ...[
                if (i > from) const SizedBox(width: gap),
                Expanded(
                  child: i >= n
                      ? const SizedBox.shrink()
                      : BandPill(
                          key: examples[i].key,
                          label: examples[i].label,
                          bare: bare,
                          playing: _tag == examples[i].key,
                          onTap: () {
                            tapHaptic(context);
                            examples[i].play(_sound!, examples[i].key);
                          },
                        ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  /// One small line over the band's buttons. [bare]: only its height.
  Widget _caption(String text, {bool bare = false}) => Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 5),
    child: Builder(
      builder: (context) {
        final style = TT.small.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        );
        return bare
            ? RichText(
                textScaler: MediaQuery.textScalerOf(context),
                text: TextSpan(
                  text: text,
                  style: DefaultTextStyle.of(context).style.merge(style),
                ),
              )
            : Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              );
      },
    ),
  );

  Widget _answers(BuildContext context) {
    final compact = compactStage(context);
    final store = _scope.store;
    if (_find) {
      return HeldRoom(
        visible: _revealed,
        child: AnswerTiles(
          motion: true,
          icons: true,
          compact: compact,
          keyOf: (i) => Key('quiz_sound_$i'),
          options: [
            for (var i = 0; i < _q.sounds.length; i++)
              (
                label: _soundName(i),
                icon: _tag == i ? Ic.audioLines : Ic.play,
                shape: null,
              ),
          ],
          stateOf: (i) => _wrongSounds.contains(i)
              ? AnswerState.wrong
              : !_answering && _correctPick != null && i == _q.correctIndex
              ? AnswerState.correct
              : _selectedSound == i
              ? AnswerState.selected
              : _answering
              ? AnswerState.open
              : AnswerState.closed,
          onTap: _playSound,
        ),
      );
    }
    if (_yesNoType) {
      return AnswerTiles(
        motion: true,
        icons: false,
        compact: compact,
        keyOf: (i) => Key('quiz_${i == 0 ? 'yes' : 'no'}'),
        // Neutral until answered: a green "yes" read as the right answer
        // even when "no" was correct.
        options: [
          (label: tr('Evet, bu', 'Yes, this one'), icon: null, shape: null),
          (label: tr('Hayır, değil', 'No, it isn\'t'), icon: null, shape: null),
        ],
        spoken: [tr('Evet', 'Yes'), tr('Hayır', 'No')],
        stateOf: (i) {
          final yes = i == 0;
          if (_answering) return AnswerState.open;
          if (yes == _q.isMatch) return AnswerState.correct;
          return yes == _yesChoice ? AnswerState.wrong : AnswerState.closed;
        },
        onTap: (i) => _yesNo(i == 0),
      );
    }
    if (_q.trainer == TrainerKind.pitch &&
        !_q.tonal &&
        store.keyboard &&
        store.transposition == 0) {
      return PianoAnswer(
        enabled: {for (final o in _q.options) int.parse(o)},
        correct: _correctPick == null ? null : int.parse(_correctPick!),
        wrong: {for (final w in _wrongPicks) int.parse(w)},
        notation: store.notation,
        onTap: _answering ? (pc) => _pick('$pc') : null,
      );
    }
    return AnswerTiles(
      motion: true,
      icons: false,
      compact: compact,
      // All twelve intervals keep three even columns.
      maxColumns: _q.options.length > 10 ? 3 : 5,
      keyOf: (i) => Key('quiz_option_${_q.options[i]}'),
      options: [
        for (final id in _q.options)
          (label: _label(id), icon: null, shape: null),
      ],
      stateOf: (i) {
        final id = _q.options[i];
        if (_correctPick == id) return AnswerState.correct;
        if (_wrongPicks.contains(id)) return AnswerState.wrong;
        return _answering ? AnswerState.open : AnswerState.closed;
      },
      onTap: (i) => _pick(_q.options[i]),
    );
  }

  /// The one main button. A question plays by itself, so until the answer
  /// it is a quiet "again"; after a miss it leads on, with a small square
  /// that plays the question once more.
  Widget _actions() {
    if (_phase == _Phase.review) {
      return Row(
        children: [
          if (!_find) ...[
            ListenAgainButton(
              key: const Key('quiz_play'),
              label: tr('Yeniden dinle', 'Hear it again'),
              onPressed: () => _play(_q.sound, _Heard.question),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: BigButton(
              key: const Key('quiz_next'),
              label: _last
                  ? tr('Devam', 'Continue')
                  : tr('Sonraki soru', 'Next question'),
              icon: Ic.arrowRight,
              onPressed: _next,
            ),
          ),
        ],
      );
    }
    if (_find) return _findActions();
    final asked = _tag == _Heard.question;
    return BigButton(
      key: const Key('quiz_play'),
      label: asked
          ? tr('Çalıyor…', 'Playing…')
          : tr('Tekrar dinle', 'Listen again'),
      icon: Ic.volume2,
      color: TC.card,
      onPressed: _answering ? () => _play(_q.sound, _Heard.question) : null,
    );
  }

  /// "Which one": listen first (a lesson), then confirm the chosen sound.
  Widget _findActions() {
    final reference = widget.forceHints;
    void listen() {
      tapHaptic(context);
      _playFindReference();
    }

    if (reference && (!_revealed || (_selectedSound == null && _answering))) {
      return BigButton(
        key: const Key('quiz_find_reference'),
        label: _revealed ? _referenceLabel : tr('Dinle', 'Listen'),
        icon: Ic.volume2,
        color: _revealed ? TC.card : null,
        onPressed: listen,
      );
    }
    return Row(
      children: [
        if (reference) ...[
          ListenAgainButton(
            key: const Key('quiz_find_reference'),
            label: _referenceLabel,
            onPressed: _answering ? listen : null,
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: BigButton(
            key: _selectedSound == null ? null : const Key('quiz_find_submit'),
            label: _submitLabel,
            icon: Ic.check,
            onPressed: _selectedSound != null && _answering
                ? _submitFind
                : null,
          ),
        ),
      ],
    );
  }

  /// Interval, chord and scale names (m2, dom7, Dorian…) are explained on
  /// request (QA-INT-01/02).
  bool get _explainable => const {
    TrainerKind.interval,
    TrainerKind.chord,
    TrainerKind.scale,
  }.contains(_q.trainer);

  List<String> get _namingRules => switch (_q.trainer) {
    TrainerKind.chord => chordNamingRules(),
    TrainerKind.scale => scaleNamingRules(),
    _ => intervalNamingRules(),
  };

  /// "m2 · Küçük 2'li", or the name alone when it has no short form.
  String _helpTitle(String id) {
    final short = _label(id);
    final full = _label(id, long: true);
    return short == full ? full : '$short · $full';
  }

  Widget _diagram(String id) => switch (_q.trainer) {
    TrainerKind.chord => NotesKeyboard.chord(Chords.byId(id), color: _color),
    TrainerKind.scale => NotesKeyboard.scale(Scales.byId(id), color: _color),
    _ => IntervalKeyboard(interval: Intervals.byId(id), color: _color),
  };

  /// What [ids] mean, with the naming rules; the clock pauses meanwhile.
  /// Text and a silent keyboard only: nothing plays, so the answer is not
  /// given away.
  Future<void> _explain(List<String> ids) async {
    final paused = _countdown?.isActive ?? false;
    _countdown?.cancel();
    await showTrainerSheet<void>(
      context,
      (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          key: const Key('quiz_explain'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ids.length == 1
                    ? _label(ids.single, long: true)
                    : tr('Bu adlar ne demek?', 'What do these names mean?'),
                style: TT.h2,
              ),
              const SizedBox(height: 12),
              for (final id in ids) ...[
                Text(_helpTitle(id), style: TT.title.copyWith(color: _color)),
                const SizedBox(height: 2),
                Text(itemFeel(_q.trainer, id), style: TT.body),
                const SizedBox(height: 12),
              ],
              if (ids.length == 1) ...[
                _diagram(ids.single),
                const SizedBox(height: 16),
              ],
              Text(tr('ADLAR NASIL OKUNUR', 'HOW NAMES READ'), style: TT.caps),
              const SizedBox(height: 6),
              for (final rule in _namingRules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $rule', style: TT.small),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (paused && _phase == _Phase.answering && _secondsLeft != null) _tick();
  }
}

/// The time left, on the stage's band; the page's own timer decides.
class _Clock extends StatelessWidget {
  const _Clock({required this.left, required this.limit});
  final int left, limit;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('Süre: $left saniye', 'Time: $left seconds'),
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const Icon(Ic.clock, size: 18, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                key: const Key('quiz_clock'),
                value: limit <= 0 ? 0 : (left / limit).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            tr('$left sn', '$left s'),
            style: TT.title.copyWith(color: Colors.white),
          ),
        ],
      ),
    ),
  );
}

/// "+1" rising from the stage to the end of the progress bar after a right
/// answer.
class _PlusOne extends StatelessWidget {
  const _PlusOne({super.key, required this.progress});

  /// Where the bar has just grown to, 0..1.
  final double progress;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) {
            // The header's bar: 20 in from the left, the counter after it.
            final end = Offset(20 + (box.maxWidth - 78) * progress, 68);
            final at = Offset.lerp(
              Offset(box.maxWidth / 2, box.maxHeight * 0.6),
              end,
              t,
            )!;
            return Stack(
              children: [
                Positioned(
                  left: at.dx,
                  top: at.dy,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, -0.5),
                    child: Opacity(
                      opacity: (1 - t * t).clamp(0.0, 1.0),
                      child: Transform.scale(scale: 1 - 0.35 * t, child: child),
                    ),
                  ),
                ),
              ],
            );
          },
          child: Material(
            color: TC.greenSoft,
            shape: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                '+1',
                style: TextStyle(
                  color: TC.green,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// One-octave piano for answering single notes (Keyboard preference).
class PianoAnswer extends StatelessWidget {
  const PianoAnswer({
    super.key,
    required this.enabled,
    required this.correct,
    required this.wrong,
    required this.notation,
    required this.onTap,
    this.noteLabel,
    this.height = 170,
  });
  final Set<int> enabled;
  final int? correct;
  final Set<int> wrong;
  final NoteNotation notation;
  final ValueChanged<int>? onTap;
  final String Function(int)? noteLabel;

  /// Lower on a short phone, where the notes written have to stay in view.
  final double height;

  /// The keys are white and black in both themes, so their inks are fixed.
  static const _black = Color(0xFF121F3D), _name = Color(0xFF526382);

  @override
  // Its height is known without the keys, which a page that fits itself to
  // the screen has to ask for.
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: LayoutBuilder(
      builder: (context, c) {
        final whiteW = c.maxWidth / 7;
        String label(int pc) =>
            noteLabel?.call(pc) ?? PitchClass.name(pc, notation);
        Color fill(int pc, bool black) => correct == pc
            ? TC.green
            : wrong.contains(pc)
            ? TC.red
            : black
            ? (enabled.contains(pc) ? _black : const Color(0xFF9AA3B2))
            : (enabled.contains(pc) ? Colors.white : const Color(0xFFF0EFF8));
        Widget key(
          int pc,
          bool black,
          double left,
          double width,
          double height,
        ) => Positioned(
          left: left,
          top: 0,
          width: width,
          height: height,
          child: Semantics(
            button: true,
            label: label(pc),
            child: GestureDetector(
              onTap: onTap != null && enabled.contains(pc)
                  ? () => onTap!(pc)
                  : null,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1),
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: fill(pc, black),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(8),
                  ),
                  border: Border.all(color: TC.line),
                ),
                // A judged key carries its mark: colour never says it alone.
                child: correct == pc || wrong.contains(pc)
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            correct == pc ? Ic.check : Ic.x,
                            size: 18,
                            color: TC.contrastOn(fill(pc, black)),
                          ),
                          if (!black)
                            Text(
                              label(pc),
                              style: TextStyle(
                                fontSize: 11,
                                color: TC.contrastOn(fill(pc, black)),
                              ),
                            ),
                        ],
                      )
                    : black
                    ? null
                    : Text(
                        label(pc),
                        style: const TextStyle(fontSize: 11, color: _name),
                      ),
              ),
            ),
          ),
        );
        const blacks = {1: 1, 3: 2, 6: 4, 8: 5, 10: 6};
        return Stack(
          children: [
            for (var i = 0; i < 7; i++)
              key(PitchClass.whiteKeys[i], false, i * whiteW, whiteW, height),
            for (final e in blacks.entries)
              key(
                e.key,
                true,
                e.value * whiteW - whiteW * 0.3,
                whiteW * 0.6,
                height * 0.62,
              ),
          ],
        );
      },
    ),
  );
}
