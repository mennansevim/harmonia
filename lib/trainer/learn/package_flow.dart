import 'dart:math';

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart';
import '../../application/result_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/learning/rhythm_next_step.dart';
import '../../domain/perception/melodic_contour.dart';
import '../../domain/perception/pitch_comparison.dart';
import '../../domain/perception/step_size.dart';
import '../../features/rhythm_imitation/rhythm_imitation_screen.dart';
import '../../infrastructure/audio/click_track.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../app/scope.dart';
import '../domain/learning_package.dart';
import '../koro/koro_hub.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'level_path.dart';
import 'listen_choice_screen.dart';

/// Test hook: the player package exercises use. Null = the device player.
@visibleForTesting
ReferenceClipPlayer Function()? packagePlayerOverride;

ReferenceClipPlayer _player() =>
    packagePlayerOverride?.call() ?? JustAudioClipPlayer(fadeOnInterrupt: true);

/// Test hook: the random source of listening rounds. Null = unseeded.
@visibleForTesting
Random Function()? packageRandomOverride;

/// Passes every call to [inner]; tells [onRecorded] about an attempt the
/// history accepted (recorded, or the same attempt again). The package
/// ledger is written from here, so only the package's own pages advance it.
class PackageHistoryTap implements ResultHistoryRepository {
  PackageHistoryTap(this.inner, this.onRecorded);
  final ResultHistoryRepository inner;
  final void Function(ResultHistoryEntry entry) onRecorded;

  @override
  Future<RecordOutcome> record(ResultHistoryEntry entry) async {
    final outcome = await inner.record(entry);
    if (outcome == RecordOutcome.recorded ||
        outcome == RecordOutcome.duplicate) {
      onRecorded(entry);
    }
    return outcome;
  }

  @override
  Future<List<ResultHistoryEntry>> load() => inner.load();
  @override
  Future<BatchRecordReport> recordAll(Iterable<ResultHistoryEntry> entries) =>
      inner.recordAll(entries);
  @override
  Future<bool> delete(String attemptId) => inner.delete(attemptId);
  @override
  Future<void> clear() => inner.clear();
}

/// Where results go when the app runs without a history (some tests).
final _fallbackHistory = InMemoryResultHistory();

ResultHistoryRepository _historyOf(BuildContext context) =>
    TrainerScope.read(context).history ?? _fallbackHistory;

/// The page that runs [task]: the exercise itself, no menu in between.
Widget packageExercise(
  PackageTask task, {
  required String title,
  required ResultHistoryRepository history,
  String? stepLabel,
  bool inCheck = false,
}) {
  final criterion34 = tr(
    'Ölçüt (taslak): 4 sorudan en az 3 doğru.',
    'Criterion (draft): at least 3 of 4 correct.',
  );
  switch (task.kind) {
    case PackageTaskKind.pitchPair:
      final level = draftPitchLevels.firstWhere(
        (l) => l.exerciseId == task.exerciseId,
      );
      return ListenChoiceScreen(
        title: title,
        stepLabel: stepLabel,
        // "İnce / kalın", not "yükseldi / alçaldı": in everyday Turkish a
        // sound that "rises" is louder, the classic beginner mix-up.
        prompt: tr(
          'İkinci ses inceldi mi, kalınlaştı mı?',
          'Did the second tone get higher or lower?',
        ),
        options: [
          (
            label: tr('İnceldi', 'Got higher'),
            icon: Ic.trendingUp,
            shape: null,
          ),
          (
            label: tr('Kalınlaştı', 'Got lower'),
            icon: Ic.trendingDown,
            shape: null,
          ),
        ],
        examples: inCheck
            ? const []
            : [
                for (final up in [true, false])
                  (
                    label: up
                        ? tr('Örnek: inceldi', 'Example: higher')
                        : tr('Örnek: kalınlaştı', 'Example: lower'),
                    icon: up ? Ic.trendingUp : Ic.trendingDown,
                    shape: null,
                    wav: () {
                      final a = 261.63;
                      final b = a * pow(2, level.centsStep / 1200);
                      return (up ? renderTonePair(a, b) : renderTonePair(b, a))
                          .encode();
                    },
                  ),
              ],
        random: packageRandomOverride?.call(),
        newRound: (rng) => PitchPairRound(level, rng),
        player: _player(),
        history: history,
        isClean: task.isClean,
        criterion: criterion34,
        allowRestart: !inCheck,
      );
    case PackageTaskKind.contour:
      final level = contourLevel(task.exerciseId);
      return ListenChoiceScreen(
        title: title,
        stepLabel: stepLabel,
        prompt: level.noteCount == 3
            ? tr(
                'Ezgi inceliyor mu, kalınlaşıyor mu?',
                'Does the tune go up or down?',
              )
            : tr('Ezginin şekli hangisi?', 'Which shape is the tune?'),
        options: [
          for (final s in level.shapes)
            (label: _shapeLabel(s), icon: _shapeIcon(s), shape: s),
        ],
        examples: inCheck
            ? const []
            : [
                for (final s in level.shapes)
                  (
                    label: tr('Örnek: ', 'Example: ') + _shapeLabel(s),
                    icon: _shapeIcon(s),
                    shape: s,
                    wav: () => renderToneSequence([
                      for (final hz in contourExample(level, s)) (hz, 0.45),
                    ], gapsAfter: List.filled(level.noteCount, 0.12)).encode(),
                  ),
              ],
        random: packageRandomOverride?.call(),
        newRound: (rng) => ContourChoiceRound(level, rng),
        player: _player(),
        history: history,
        isClean: task.isClean,
        criterion: criterion34,
        allowRestart: !inCheck,
      );
    case PackageTaskKind.stepSize:
      final level = task.stepSizeLevel;
      return ListenChoiceScreen(
        title: title,
        stepLabel: stepLabel,
        prompt: tr(
          'İkinci ses tam ses mi, yarım ses mi yukarıda?',
          'Is the second tone a whole step or a half step higher?',
        ),
        options: [
          for (final st in level.steps)
            (label: _stepLabel(st), icon: _stepIcon(st), shape: null),
        ],
        // Unscored, both from Do: the one place the start note stays put.
        examples: inCheck
            ? const []
            : [
                for (final st in level.steps)
                  (
                    label: st == StepSize.semitone
                        ? tr(
                            'Örnek: Do–Re♭ (yarım ses)',
                            'Example: Do–Re♭ (half)',
                          )
                        : tr(
                            'Örnek: Do–Re (tam ses)',
                            'Example: Do–Re (whole)',
                          ),
                    icon: _stepIcon(st),
                    shape: null,
                    wav: () {
                      final hz = stepSizeExample(st);
                      return renderTonePair(hz[0], hz[1]).encode();
                    },
                  ),
              ],
        random: packageRandomOverride?.call(),
        newRound: (rng) => StepSizeChoiceRound(level, rng),
        player: _player(),
        history: history,
        isClean: task.isClean,
        criterion: criterion34,
        allowRestart: !inCheck,
      );
    case PackageTaskKind.rhythm:
      // Not ladder mode: the rhythm echo's own clean rule decides
      // (RhythmNextStepPolicy.isClean), not the adjustable pass percent;
      // the ladder level is left untouched.
      return RhythmImitationScreen(
        title: title,
        patterns: [task.rhythmPattern],
        history: history,
        player: packagePlayerOverride?.call(),
        packageStep: true,
        inCheck: inCheck,
      );
  }
}

String _stepLabel(StepSize s) => switch (s) {
  StepSize.semitone => tr('Yarım ses', 'Half step'),
  StepSize.wholeTone => tr('Tam ses', 'Whole step'),
};

IconData _stepIcon(StepSize s) => switch (s) {
  StepSize.semitone => Ic.arrowUpRight,
  StepSize.wholeTone => Ic.trendingUp,
};

IconData _skillIcon(PackageSkill s) => switch (s) {
  PackageSkill.beat => Ic.hand,
  PackageSkill.interval => Ic.arrowUpDown,
  PackageSkill.direction => Ic.trendingUp,
};

String _shapeLabel(ContourShape s) => switch (s) {
  ContourShape.up => tr('İnceliyor (çıkıyor)', 'Goes up'),
  ContourShape.down => tr('Kalınlaşıyor (iniyor)', 'Goes down'),
  ContourShape.arch => tr('Çıkıp iniyor (tepe)', 'Up, then down (peak)'),
  ContourShape.valley => tr('İnip çıkıyor (çukur)', 'Down, then up (dip)'),
};

IconData _shapeIcon(ContourShape s) => switch (s) {
  ContourShape.up => Ic.trendingUp,
  ContourShape.down => Ic.trendingDown,
  ContourShape.arch => Ic.arrowUpRight,
  ContourShape.valley => Ic.arrowDownRight,
};

/// The page for [step]: the exercise for practice, the check flow for a
/// level check.
Widget packageStepPage(LearningPackage package, PackageStep step) =>
    step.isCheck
    ? PackageCheckFlow(package: package, check: step)
    : PackagePracticePage(package: package, step: step);

/// Opens [step] and returns once the learner leaves it.
Future<void> openPackageStep(
  BuildContext context,
  LearningPackage package,
  PackageStep step,
) => Navigator.of(context).push<Object?>(
  MaterialPageRoute(builder: (_) => packageStepPage(package, step)),
);

/// A practice step: its exercise, with every valid result of exactly that
/// exercise written to the package ledger.
class PackagePracticePage extends StatefulWidget {
  const PackagePracticePage({
    super.key,
    required this.package,
    required this.step,
  });
  final LearningPackage package;
  final PackageStep step;

  @override
  State<PackagePracticePage> createState() => _PackagePracticePageState();
}

class _PackagePracticePageState extends State<PackagePracticePage> {
  late final Widget _page;

  @override
  void initState() {
    super.initState();
    final scope = TrainerScope.read(context);
    final store = scope.store;
    _page = packageExercise(
      widget.step.task!,
      title: widget.step.title,
      history: PackageHistoryTap(
        _historyOf(context),
        (e) => store.recordPackagePractice(widget.package, widget.step, e),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _page;
}

/// Level check: what it measures, then each part once, then the verdict.
/// Each part counts its first valid round; a part left without one ends
/// the check with nothing recorded (no pass, no fail).
class PackageCheckFlow extends StatefulWidget {
  const PackageCheckFlow({
    super.key,
    required this.package,
    required this.check,
  });
  final LearningPackage package;
  final PackageStep check;

  @override
  State<PackageCheckFlow> createState() => _PackageCheckFlowState();
}

enum _CheckStage { intro, running, aborted, verdict }

class _PackageCheckFlowState extends State<PackageCheckFlow> {
  _CheckStage _stage = _CheckStage.intro;
  CheckMark? _mark;

  Future<void> _run() async {
    final store = TrainerScope.read(context).store;
    final history = _historyOf(context);
    final parts = widget.check.parts;
    final entries = List<ResultHistoryEntry?>.filled(parts.length, null);
    setState(() => _stage = _CheckStage.running);
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      final tap = PackageHistoryTap(history, (e) {
        if (entries[i] == null &&
            e.result.isValid &&
            part.task.matches(e.result)) {
          entries[i] = e;
        }
      });
      await Navigator.of(context).push<Object?>(
        MaterialPageRoute(
          builder: (_) => packageExercise(
            part.task,
            title: widget.check.title,
            history: tap,
            stepLabel: trCaps(
              tr(
                'Kontrol ${i + 1}/${parts.length} · ${part.task.skill.title}',
                'Check ${i + 1}/${parts.length} · ${part.task.skill.title}',
              ),
            ),
            inCheck: true,
          ),
        ),
      );
      if (!mounted) return;
      if (entries[i] == null) {
        setState(() => _stage = _CheckStage.aborted);
        return;
      }
    }
    final mark = store.recordPackageCheck(widget.package, widget.check, [
      for (final e in entries) e!,
    ]);
    setState(() {
      _mark = mark;
      _stage = mark == null ? _CheckStage.aborted : _CheckStage.verdict;
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.package.levelOf(widget.check.id);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(title: widget.check.title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: switch (_stage) {
                  _CheckStage.intro || _CheckStage.running => _intro(level),
                  _CheckStage.aborted => _aborted(),
                  _CheckStage.verdict => _verdict(level, _mark!),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _intro(PackageLevel level) => [
    Text(
      tr(
        '${widget.package.title} · Seviye ${level.number}',
        '${widget.package.title} · Level ${level.number}',
      ),
      style: TT.crumb,
    ),
    const SizedBox(height: 6),
    Semantics(header: true, child: Text(widget.check.title, style: TT.h1)),
    const SizedBox(height: 10),
    Text(
      tr(
        'Bu kontrol yalnız şu becerileri ölçer; her bölümün ilk geçerli '
            'turu sayılır. Yarıda bırakırsan hiçbir sonuç yazılmaz.',
        'This check measures only these skills; the first valid round of '
            'each part counts. If you leave half way, nothing is recorded.',
      ),
      style: TT.body,
    ),
    const SizedBox(height: 14),
    for (final (i, part) in widget.check.parts.indexed) ...[
      AppCard(
        child: Row(
          children: [
            TintIcon(_skillIcon(part.task.skill)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}. ${part.task.skill.title}', style: TT.title),
                  const SizedBox(height: 2),
                  Text(_partRule(part), style: TT.small),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
    ],
    const SizedBox(height: 8),
    BigButton(
      key: const Key('check_start'),
      label: tr('Kontrole başla', 'Start the check'),
      icon: Ic.play,
      busy: _stage == _CheckStage.running,
      onPressed: _stage == _CheckStage.running ? null : _run,
    ),
  ];

  String _partRule(CheckPart part) => part.task.kind == PackageTaskKind.rhythm
      ? tr(
          'Ritim tekrarı: eksik ve fazla vuruş yok, ortalama kayma en çok '
              '${RhythmNextStepPolicy.maxMeanAbsOffsetMs.round()} ms (taslak ölçüt).',
          'Rhythm echo: no missed or extra taps, mean offset at most '
              '${RhythmNextStepPolicy.maxMeanAbsOffsetMs.round()} ms (draft criterion).',
        )
      : tr(
          'Dinleme: 4 sorudan en az 3 doğru (taslak ölçüt).',
          'Listening: at least 3 of 4 correct (draft criterion).',
        );

  List<Widget> _aborted() => [
    const SizedBox(height: 12),
    Semantics(
      liveRegion: true,
      child: Text(
        tr('Kontrol tamamlanmadı', 'The check was not finished'),
        key: const Key('check_aborted'),
        style: TT.h2,
      ),
    ),
    const SizedBox(height: 8),
    Text(
      tr(
        'Bir bölüm geçerli bir turla bitmedi. Bu yüzden ne başarı ne başarısızlık '
            'yazıldı. İstediğin zaman yeniden deneyebilirsin.',
        'A part did not end with a valid round, so neither a pass nor a fail '
            'was recorded. You can try again any time.',
      ),
      style: TT.body,
    ),
    const SizedBox(height: 18),
    BigButton(
      key: const Key('check_retry'),
      label: tr('Yeniden dene', 'Try again'),
      onPressed: () => setState(() => _stage = _CheckStage.intro),
    ),
    const SizedBox(height: 8),
    TextLink(
      tr('Şimdilik bırak', 'Leave it for now'),
      onTap: () => Navigator.of(context).pop(false),
    ),
  ];

  List<Widget> _verdict(PackageLevel level, CheckMark mark) {
    final store = TrainerScope.read(context).store;
    final cursor = PackageCursor.of(
      widget.package,
      store.ledgerOf(widget.package.id),
    );
    final parts = widget.check.parts;
    return [
      const SizedBox(height: 12),
      Semantics(
        liveRegion: true,
        child: Text(
          mark.passed
              ? tr(
                  'Seviye ${level.number} geçildi',
                  'Level ${level.number} passed',
                )
              : tr('Bu sefer olmadı', 'Not this time'),
          key: const Key('check_verdict'),
          style: TT.h1,
        ),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < parts.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Icon(
                mark.partsPassed[i] ? Ic.circleCheck : Ic.circle,
                color: mark.partsPassed[i] ? TC.green : TC.coralDeep,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${parts[i].task.skill.title}: '
                  '${mark.partsPassed[i] ? tr('geçti', 'passed') : tr('tekrar gerekli', 'needs review')}',
                  style: TT.body,
                ),
              ),
            ],
          ),
        ),
      const SizedBox(height: 14),
      if (mark.passed && cursor.finished) ...[
        Text(
          widget.package.moreLevelsLater
              ? tr(
                  'Şimdilik açık olan son seviyeyi bitirdin.',
                  'You finished the last level open for now.',
                )
              : tr(
                  '${widget.package.title} paketini bitirdin.',
                  'You finished ${widget.package.title}.',
                ),
          style: TT.body,
        ),
        const SizedBox(height: 14),
        BigButton(
          key: const Key('check_finish'),
          label: tr('Paket sonunu gör', 'See the package end'),
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => PackageCompleteScreen(package: widget.package),
            ),
          ),
        ),
      ] else if (mark.passed) ...[
        Text(
          tr(
            'Seviye ${cursor.level.number} açıldı: ${cursor.level.title}.',
            'Level ${cursor.level.number} is open: ${cursor.level.title}.',
          ),
          key: const Key('check_unlocked'),
          style: TT.body,
        ),
        const SizedBox(height: 14),
        BigButton(
          key: const Key('check_continue'),
          label: tr('Devam et', 'Continue'),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ] else ...[
        if (cursor.review != null) ...[
          Text(
            tr(
              'Önerilen tekrar: ${cursor.review!.title}. Sonra kontrolü '
                  'yeniden dene.',
              'Suggested review: ${cursor.review!.title}. Then try the check '
                  'again.',
            ),
            style: TT.body,
          ),
          const SizedBox(height: 14),
          BigButton(
            key: const Key('check_review'),
            label: tr('Tekrara başla', 'Start the review'),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<Object?>(
                builder: (_) => packageStepPage(widget.package, cursor.review!),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        SoftButton(
          key: const Key('check_again'),
          label: tr('Kontrolü yeniden dene', 'Try the check again'),
          onPressed: () => setState(() => _stage = _CheckStage.intro),
        ),
        const SizedBox(height: 8),
        TextLink(
          tr('Şimdilik bırak', 'Leave it for now'),
          onTap: () => Navigator.of(context).pop(true),
        ),
      ],
    ];
  }
}

/// The package's levels: every step of the open levels (done ones ticked,
/// the next one marked), the locked level in one line, "I know this" and a
/// way back to earlier levels for review.
class PackageLevelsScreen extends StatelessWidget {
  const PackageLevelsScreen({super.key, required this.package});
  final LearningPackage package;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final ledger = store.ledgerOf(package.id);
    final cursor = PackageCursor.of(package, ledger);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(title: package.title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  for (final level in package.levels)
                    if (cursor.isUnlocked(level))
                      ..._level(context, level, ledger, cursor)
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Icon(Ic.lock, size: 16, color: TC.muted),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                nextLevelLine(cursor, level),
                                key: Key('pkg_locked_${level.number}'),
                                style: TT.small,
                              ),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 24),
                  if (store.packageChoice != null ||
                      store.activePackage != null)
                    Center(
                      child: TextLink(
                        tr('Paketi bırak', 'Leave the package'),
                        onTap: () => _leave(context, store),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context, TrainerStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(tr('Paketi bırak?', 'Leave the package?')),
        content: Text(
          tr(
            'İlerlemen silinmez; Egzersizler\'den yeniden başlatabilirsin.',
            'Your progress is kept; you can restart it from Exercises.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(tr('Vazgeç', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(tr('Bırak', 'Leave')),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    store.choosePackage(null);
    Navigator.of(context).pop();
  }

  List<Widget> _level(
    BuildContext context,
    PackageLevel level,
    PackageLedger ledger,
    PackageCursor cursor,
  ) {
    final current = !cursor.finished && cursor.level == level;
    final passed = ledger.checkPassed(level.check.id);
    return [
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: Tag(
          levelStateWord(levelStateOf(cursor, level)),
          color: levelStateOf(cursor, level) == LevelState.passed
              ? TC.green
              : TC.primary,
        ),
      ),
      const SizedBox(height: 6),
      Semantics(
        header: true,
        child: Text(
          tr(
            'Seviye ${level.number} · ${level.title}',
            'Level ${level.number} · ${level.title}',
          ),
          style: TT.h2,
        ),
      ),
      const SizedBox(height: 4),
      Text(level.goal, style: TT.small),
      const SizedBox(height: 10),
      RowGroup(
        children: [
          for (final s in level.steps)
            GroupRow(
              key: Key('pkg_step_${s.id}'),
              title: s.title,
              subtitle: s.isCheck
                  ? (ledger.checkPassed(s.id)
                        ? tr('Geçildi', 'Passed')
                        : s.subtitle)
                  : !ledger.passed(s.id) && ledger.practiced(s.id)
                  ? tr(
                      'Denendi · geçmek için ölçütü bir turda karşıla',
                      'Tried · meet the criterion in one round to pass',
                    )
                  : s.subtitle,
              dim: s.isCheck ? ledger.checkPassed(s.id) : ledger.passed(s.id),
              leading: Icon(
                (s.isCheck ? ledger.checkPassed(s.id) : ledger.passed(s.id))
                    ? Ic.circleCheck
                    : s.isCheck
                    ? Ic.flag
                    : Ic.circle,
                color: cursor.step == s ? TC.primary : TC.muted,
                semanticLabel:
                    (s.isCheck ? ledger.checkPassed(s.id) : ledger.passed(s.id))
                    ? tr('Geçildi', 'Passed')
                    : cursor.step == s
                    ? tr('Sıradaki', 'Next')
                    : null,
              ),
              trailing: Icon(Ic.chevronRight, color: TC.muted),
              onTap: () => openPackageStep(context, package, s),
            ),
        ],
      ),
      if (current && !passed && cursor.step?.isCheck != true) ...[
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextLink(
            tr(
              'Bu konuyu biliyorum · kontrole geç',
              'I know this · go to the check',
            ),
            key: Key('pkg_know_${level.number}'),
            onTap: () => openPackageStep(context, package, level.check),
          ),
        ),
      ],
      const SizedBox(height: 12),
    ];
  }
}

/// "Sonraki: Seviye 2 · Kısa motifler — Seviye 1 kontrolünü geçince açılır".
String nextLevelLine(PackageCursor cursor, PackageLevel level) {
  final i = cursor.package.levels.indexOf(level);
  final before = i > 0 ? cursor.package.levels[i - 1] : null;
  return tr(
    'Seviye ${level.number} · ${level.title} — '
        '${before == null ? '' : 'Seviye ${before.number} kontrolünü geçince açılır'}',
    'Level ${level.number} · ${level.title} — '
        '${before == null ? '' : 'opens after the Level ${before.number} check'}',
  );
}

/// The package's end: what was done, a way back to every step, and free
/// practice. Nothing is sold here.
class PackageCompleteScreen extends StatelessWidget {
  const PackageCompleteScreen({super.key, required this.package});
  final LearningPackage package;

  @override
  Widget build(BuildContext context) {
    final next = nextPackageAfter(package);
    final partial = package.moreLevelsLater;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(title: package.title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Icon(Ic.partyPopper, size: 56, color: TC.primary),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      partial
                          ? tr(
                              'Seviye ${package.levels.length} tamamlandı',
                              'Level ${package.levels.length} complete',
                            )
                          : tr(
                              '${package.title} tamamlandı',
                              '${package.title} complete',
                            ),
                      key: const Key('pkg_complete'),
                      style: TT.h1,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    partial
                        ? tr(
                            '${package.title}: şimdilik açık olan seviyeleri '
                                'bitirdin. Sonraki seviyeler hazırlanıyor; '
                                'çalışmaların açık kalır.',
                            '${package.title}: you finished the levels open '
                                'for now. More levels are on the way; every '
                                'step stays open for review.',
                          )
                        : tr(
                            '${package.levels.length} seviyenin kontrolünü geçtin. '
                                'Çalışmaların açık kalır; istediğini tekrar edebilirsin.',
                            'You passed all ${package.levels.length} level checks. '
                                'Every step stays open for review.',
                          ),
                    style: TT.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  for (final l in package.levels)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(Ic.circleCheck, color: TC.green),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tr(
                                'Seviye ${l.number} · ${l.title}',
                                'Level ${l.number} · ${l.title}',
                              ),
                              style: TT.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  if (next != null && !partial) ...[
                    BigButton(
                      key: const Key('pkg_complete_next'),
                      label:
                          next.startLabel ??
                          tr(
                            '${next.title} paketine başla',
                            'Start ${next.title}',
                          ),
                      icon: Ic.play,
                      onPressed: () => startNextPackage(context, next),
                    ),
                    const SizedBox(height: 8),
                    SoftButton(
                      key: const Key('pkg_complete_review'),
                      label: tr(
                        '${package.title} paketini tekrar et',
                        'Review ${package.title}',
                      ),
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => PackageLevelsScreen(package: package),
                        ),
                      ),
                    ),
                  ] else
                    BigButton(
                      key: const Key('pkg_complete_review'),
                      label: tr(
                        'Önceki çalışmalara dön',
                        'Back to earlier steps',
                      ),
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => PackageLevelsScreen(package: package),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextLink(
                    tr('Serbest pratik', 'Free practice'),
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const KoroHub(freePractice: true),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// PKG-02: moves the learner on to [next] (the daily lesson follows it)
/// and opens its one next step in place of the current page.
/// [replace]: the current page is a package end, not a tab.
Future<void> startNextPackage(
  BuildContext context,
  LearningPackage next, {
  bool replace = true,
}) async {
  final store = TrainerScope.read(context).store;
  store.choosePackage(next.id, everyDay: true);
  final cursor = PackageCursor.of(next, store.ledgerOf(next.id));
  final step = cursor.step;
  final route = MaterialPageRoute<Object?>(
    builder: (_) => step == null
        ? PackageLevelsScreen(package: next)
        : packageStepPage(next, step),
  );
  final nav = Navigator.of(context);
  await (replace ? nav.pushReplacement(route) : nav.push(route));
}

/// The package on top of Exercises: package and level, the one next step
/// and "Devam et"; under it the level's steps and free practice, and the
/// next level in one line.
class PackageHero extends StatelessWidget {
  const PackageHero({super.key, required this.cursor});
  final PackageCursor cursor;

  @override
  Widget build(BuildContext context) {
    final package = cursor.package;
    final step = cursor.step;
    final level = cursor.level;
    final next = cursor.nextLevel;
    final store = TrainerScope.of(context).store;
    // PKG-02: at a finished package's end the hero offers the next one.
    final nextPackage = cursor.finished && !package.moreLevelsLater
        ? nextPackageAfter(package)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: LevelPath(
            cursor: cursor,
            ledger: store.ledgerOf(package.id),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => PackageLevelsScreen(package: package),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        HeroCard(
          key: const Key('pkg_hero'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                trCaps(
                  tr(
                    '${package.title} · Seviye ${level.number}',
                    '${package.title} · Level ${level.number}',
                  ),
                ),
                style: TT.heroCaps,
              ),
              const SizedBox(height: 8),
              Text(
                cursor.finished
                    ? tr('Paket tamamlandı', 'Package complete')
                    : step!.title,
                key: const Key('pkg_hero_step'),
                style: TT.title.copyWith(
                  color: TC.onHero,
                  fontSize: 20,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                cursor.finished
                    ? tr(
                        'Çalışmaların açık; istediğini tekrar et.',
                        'Every step is open for review.',
                      )
                    : cursor.review != null
                    ? tr(
                        'Kontrolde zorlandığın konu için kısa bir tekrar; '
                            'sonra kontrolü yeniden dene.',
                        'A short review of what the check found hard; '
                            'then try the check again.',
                      )
                    : step!.subtitle,
                style: TextStyle(
                  color: TC.heroMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              BigButton(
                key: const Key('pkg_continue'),
                label: nextPackage != null
                    ? (nextPackage.startLabel ??
                          tr(
                            '${nextPackage.title} paketine başla',
                            'Start ${nextPackage.title}',
                          ))
                    : cursor.finished
                    ? tr('Paket sonunu gör', 'See the package end')
                    : tr('Devam et', 'Continue'),
                icon: Ic.play,
                onPressed: () => nextPackage != null
                    ? startNextPackage(context, nextPackage, replace: false)
                    : cursor.finished
                    ? Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) =>
                              PackageCompleteScreen(package: package),
                        ),
                      )
                    : openPackageStep(context, package, step!),
              ),
              if (nextPackage != null)
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    key: const Key('pkg_see_end'),
                    style: TextButton.styleFrom(foregroundColor: TC.onHero),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => PackageCompleteScreen(package: package),
                      ),
                    ),
                    child: Text(
                      tr('Paket sonunu gör', 'See the package end'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
              if (!cursor.finished && step?.isCheck != true)
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    key: const Key('pkg_know'),
                    style: TextButton.styleFrom(foregroundColor: TC.onHero),
                    onPressed: () =>
                        openPackageStep(context, package, level.check),
                    child: Text(
                      tr(
                        'Bu konuyu biliyorum · kontrole geç',
                        'I know this · go to the check',
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        RowGroup(
          children: [
            GroupRow(
              key: const Key('pkg_see_level'),
              title: tr(
                'Bu seviyedeki ${level.steps.length} çalışmayı gör',
                'See the ${level.steps.length} steps of this level',
              ),
              leading: Icon(Ic.listMusic, color: TC.primary),
              trailing: Icon(Ic.chevronRight, color: TC.muted),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => PackageLevelsScreen(package: package),
                ),
              ),
            ),
            GroupRow(
              key: const Key('pkg_free_practice'),
              title: tr('Serbest pratik', 'Free practice'),
              subtitle: tr(
                'Tüm egzersizler ve kategoriler',
                'Every exercise and category',
              ),
              leading: Icon(Ic.music2, color: TC.primary),
              trailing: Icon(Ic.chevronRight, color: TC.muted),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => const KoroHub(freePractice: true),
                ),
              ),
            ),
          ],
        ),
        if (!cursor.finished && next != null) ...[
          const SizedBox(height: 10),
          Text(
            tr('Sonraki: ', 'Next: ') + nextLevelLine(cursor, next),
            key: const Key('pkg_next_level'),
            style: TT.small,
          ),
        ],
      ],
    );
  }
}

/// One confirmation before a tap rearranges Today and Exercises.
Future<void> _confirmStart(
  BuildContext context,
  TrainerStore store,
  LearningPackage p,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(tr('${p.title} başlasın mı?', 'Start ${p.title}?')),
      content: Text(
        tr(
          'Günlük dersin bu paketten gelir ve Egzersizler önce paketi '
              'gösterir. Diğer derslerin Serbest pratik\'te açık kalır; '
              'paketi istediğin zaman bırakabilirsin.',
          'Your daily lesson comes from this package and Exercises shows it '
              'first. Your other lessons stay open in Free practice; you can '
              'leave the package any time.',
        ),
      ),
      actions: [
        TextButton(
          key: const Key('pkg_start_cancel'),
          onPressed: () => Navigator.pop(d, false),
          child: Text(tr('Vazgeç', 'Cancel')),
        ),
        TextButton(
          key: const Key('pkg_start_confirm'),
          onPressed: () => Navigator.pop(d, true),
          child: Text(tr('Başlat', 'Start')),
        ),
      ],
    ),
  );
  if (ok == true) store.choosePackage(p.id, everyDay: true);
}

/// For learners without a package (free practice): start Müziğe Başlangıç.
class PackageStartCard extends StatelessWidget {
  const PackageStartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final p = musicIntro;
    final steps = p.levels.fold(0, (n, l) => n + l.steps.length);
    return AppCard(
      key: const Key('pkg_start_card'),
      child: Row(
        children: [
          const TintIcon(Ic.flag),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title, style: TT.title),
                const SizedBox(height: 2),
                Text(
                  tr(
                    '${p.levels.length} seviye · $steps kısa çalışma · ücretsiz',
                    '${p.levels.length} levels · $steps short steps · free',
                  ),
                  style: TT.small,
                ),
              ],
            ),
          ),
          TextLink(
            tr('Başlat', 'Start'),
            key: const Key('pkg_start'),
            onTap: () => _confirmStart(context, store, p),
          ),
        ],
      ),
    );
  }
}
