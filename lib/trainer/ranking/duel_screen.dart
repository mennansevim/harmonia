import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import '../../application/ranking/ranking_backend.dart';
import '../../application/ranking/ranking_controller.dart';
import '../../domain/lang.dart';
import '../../domain/ranking/melody_duel.dart';
import '../app/scope.dart';
import '../koro/melody_echo.dart';
import '../koro/melody_echo_levels.dart';
import '../prepare/stair_scene.dart' show JellyMouth, paintJellyFace;
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/kit.dart';
import '../ui/result_stage.dart';
import 'ranking_scope.dart';

/// Opens the singer's turn for [melodyId] and calls [onScored] with the
/// first measured take. Tests pass their own; the app opens the echo
/// screen in duel mode.
typedef DuelSinger =
    Widget Function(String melodyId, void Function(int right, int steps));

/// The echo melody of [id], or null when this version has no such melody.
EchoMelody? duelMelody(String id) {
  for (final level in echoLevels) {
    for (final m in level.melodies) {
      if (m.id == id) return m;
    }
  }
  return null;
}

/// Melody duel (DUEL-01): sing one echo melody, send it to a friend, the
/// friend sings the same melody in their own range. Only "notes right /
/// steps" is shared, never audio.
class DuelScreen extends StatefulWidget {
  const DuelScreen({super.key, this.random, this.singer});
  final math.Random? random;
  final DuelSinger? singer;

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  Future<List<MelodyDuel>?>? _duels;
  Future<List<RankingFriend>?>? _friends;
  String? _note;
  bool _busy = false;

  RankingController? get _c => RankingScope.maybeRead(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_duels == null) _refresh();
  }

  void _refresh() {
    final c = _c;
    if (c == null || !c.canDuel) return;
    setState(() {
      _duels = c.duelList();
      _friends = c.friends();
    });
  }

  void _error() {
    final c = _c;
    setState(() => _note = rankingErrorText(c?.lastError ?? 'offline', tr));
  }

  /// One turn: the take's score, or null when no measured take came back.
  Future<DuelScore?> _sing(String melodyId) async {
    DuelScore? got;
    void scored(int right, int steps) => got = DuelScore.tryNew(right, steps);
    final singer = widget.singer;
    if (singer == null && !TrainerScope.of(context).liveAudio) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Düello yalnız cihazda, mikrofonla oynanır.',
              'Duels are played on a device, with the microphone.',
            ),
          ),
        ),
      );
      return null;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            singer?.call(melodyId, scored) ??
            MelodyEchoScreen(duelMelodyId: melodyId, onDuelScored: scored),
      ),
    );
    return got;
  }

  Future<void> _challenge(RankingFriend friend) async {
    final c = _c;
    if (c == null || _busy) return;
    final store = TrainerScope.read(context).store;
    final level = store.melodyEchoLevel.clamp(0, store.playableMelodyLevel);
    final melody = pickEchoMelody(_random, level);
    setState(() => _busy = true);
    try {
      final score = await _sing(melody.id);
      if (!mounted) return;
      if (score == null) {
        setState(
          () => _note = tr(
            'Ölçülen bir deneme olmadı; düello gönderilmedi.',
            'No measured take; the duel was not sent.',
          ),
        );
        return;
      }
      final id = await c.createDuel(
        friendCode: friend.friendCode,
        melodyId: melody.id,
        contentVersion: echoContentVersion,
        score: score,
      );
      if (!mounted) return;
      if (id == null) return _error();
      setState(
        () => _note = tr(
          '${friend.nickname} için düello gönderildi: '
              '${score.right}/${score.steps} nota.',
          'Duel sent to ${friend.nickname}: '
              '${score.right}/${score.steps} notes.',
        ),
      );
      _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _answer(MelodyDuel d) async {
    final c = _c;
    if (c == null || _busy) return;
    setState(() => _busy = true);
    try {
      final score = await _sing(d.melodyId);
      if (!mounted) return;
      if (score == null) {
        setState(
          () => _note = tr(
            'Ölçülen bir deneme olmadı; sıra hâlâ sende.',
            'No measured take; it is still your turn.',
          ),
        );
        return;
      }
      if (!await c.answerDuel(d.id, score)) return _error();
      if (!mounted) return;
      setState(() => _note = null);
      _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decline(MelodyDuel d) async {
    final c = _c;
    if (c == null) return;
    if (!await c.declineDuel(d.id)) return _error();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final c = RankingScope.maybeOf(context);
    return ExercisePage(
      tone: StageTone.voice,
      header: ExerciseHeader(
        category: tr('Sıralama / Düello', 'Rankings / Duel'),
        title: tr('Ezgi düellosu', 'Melody duel'),
        onBack: () => Navigator.of(context).pop(),
      ),
      body: ResultBody(
        stage: ResultStage(
          title: tr('Aynı ezgi, iki ses', 'One melody, two voices'),
          text: tr(
            'Bir ezgi söyle, arkadaşına gönder; o da aynı ezgiyi '
                'kendi ses aralığında söylesin. İlk ölçülen deneme '
                'sayılır.',
            'Sing a melody and send it to a friend, who sings the '
                'same melody in their own range. The first '
                'measured take counts.',
          ),
          scene: const _DuelScene(),
        ),
        below: [
          const SizedBox(height: 10),
          Text(
            tr(
              'Yalnız doğru nota sayısı paylaşılır; ses kaydın '
                  'cihazından çıkmaz. Sonuç cihazda doğrulanmamış bir '
                  'göstergedir; sıralamaya, seviyeye ve XP\'ye girmez. '
                  'Yanlış oktav doğru sayılmaz.',
              'Only the number of right notes is shared; your '
                  'recording never leaves the device. The result is '
                  'a device-unverified indicator; it is not ranked '
                  'and gives no level or XP. A wrong octave does not '
                  'count.',
            ),
            key: const Key('duel_privacy'),
            style: TT.small,
          ),
          const SizedBox(height: 16),
          if (_note != null) ...[
            Text(_note!, key: const Key('duel_note'), style: TT.body),
            const SizedBox(height: 12),
          ],
          if (c == null || !c.canDuel)
            Text(
              tr(
                'Düello için sıralamaya katılmış olman ve bu sürümde '
                    'düello sunucusunun açık olması gerekir.',
                'Duels need you to have joined the rankings and the '
                    'duel server to be on in this version.',
              ),
              key: const Key('duel_off'),
              style: TT.body,
            )
          else ...[
            _duelsCard(),
            const SizedBox(height: 16),
            _friendsCard(),
          ],
        ],
      ),
    );
  }

  Widget _duelsCard() => FutureBuilder<List<MelodyDuel>?>(
    future: _duels,
    builder: (context, snap) {
      final now = DateTime.now().toUtc();
      final all = snap.data ?? const <MelodyDuel>[];
      final mine = [
        for (final d in all)
          if (d.state(now) == DuelState.myTurn) d,
      ];
      final rest = [
        for (final d in all)
          if (d.state(now) != DuelState.myTurn) d,
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mine.isNotEmpty)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Sıra sende', 'Your turn'), style: TT.h3),
                  for (final d in mine) _turnRow(d),
                ],
              ),
            ),
          if (mine.isNotEmpty) const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Düellolar', 'Duels'), style: TT.h3),
                const SizedBox(height: 6),
                if (rest.isEmpty)
                  Text(
                    tr(
                      'Henüz düello yok. Aşağıdan bir arkadaşına meydan oku.',
                      'No duels yet. Challenge a friend below.',
                    ),
                    style: TT.small,
                  ),
                for (final d in rest) _resultRow(d, now),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _turnRow(MelodyDuel d) {
    final melody = duelMelody(d.melodyId);
    final playable = melody != null && d.contentVersion == echoContentVersion;
    final theirs = d.theirs;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theirs == null
                ? d.nickname
                : tr(
                    '${d.nickname}: ${theirs.right}/${theirs.steps} nota. '
                        'Geçebilir misin?',
                    '${d.nickname}: ${theirs.right}/${theirs.steps} notes. '
                        'Can you beat it?',
                  ),
            key: Key('duel_turn_${d.id}'),
            style: TT.body,
          ),
          if (!playable)
            Text(
              tr(
                'Bu ezgi uygulamanın bu sürümünde yok; güncelleyince '
                    'söyleyebilirsin.',
                'This melody is not in this version of the app; update '
                    'to sing it.',
              ),
              style: TT.small,
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: BigButton(
                  key: Key('duel_sing_${d.id}'),
                  label: tr('Söyle', 'Sing'),
                  icon: Ic.mic,
                  busy: _busy,
                  onPressed: playable && !_busy
                      ? () => unawaited(_answer(d))
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              TextLink(
                tr('Geç', 'Decline'),
                key: Key('duel_decline_${d.id}'),
                onTap: () => unawaited(_decline(d)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultRow(MelodyDuel d, DateTime now) {
    final mine = d.mine, theirs = d.theirs;
    String score(DuelScore? s) => s == null ? '–' : '${s.right}/${s.steps}';
    final status = switch (d.state(now)) {
      DuelState.waiting => tr(
        '${d.nickname} henüz söylemedi',
        '${d.nickname} has not sung yet',
      ),
      DuelState.expired => tr('Süresi doldu', 'Expired'),
      DuelState.myTurn => '',
      DuelState.finished => switch (d.outcome!) {
        DuelOutcome.won => tr('Kazandın', 'You won'),
        DuelOutcome.lost => tr('${d.nickname} kazandı', '${d.nickname} won'),
        DuelOutcome.tie => tr('Berabere', 'A tie'),
      },
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            d.outcome == DuelOutcome.won ? Ic.trophy : Ic.micVocal,
            color: familyTint(StageTone.voice).$2,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    'Sen ${score(mine)} · ${d.nickname} ${score(theirs)}',
                    'You ${score(mine)} · ${d.nickname} ${score(theirs)}',
                  ),
                  key: Key('duel_row_${d.id}'),
                  style: TT.body,
                ),
                Text(status, style: TT.small),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _friendsCard() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('Meydan oku', 'Challenge'), style: TT.h3),
        const SizedBox(height: 6),
        FutureBuilder<List<RankingFriend>?>(
          future: _friends,
          builder: (context, snap) {
            final list = snap.data ?? const <RankingFriend>[];
            if (list.isEmpty) {
              return Text(
                tr(
                  'Önce sıralama ekranından bir arkadaş ekle.',
                  'Add a friend on the rankings screen first.',
                ),
                style: TT.small,
              );
            }
            return Column(
              children: [
                for (final f in list)
                  Row(
                    children: [
                      Expanded(child: Text(f.nickname, style: TT.body)),
                      TextButton.icon(
                        key: Key('duel_challenge_${f.friendCode}'),
                        onPressed: _busy
                            ? null
                            : () => unawaited(_challenge(f)),
                        icon: Icon(
                          Ic.mic,
                          color: familyTint(StageTone.voice).$2,
                          size: 18,
                        ),
                        label: Text(tr('Söyle ve gönder', 'Sing and send')),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

/// Two jellies turned to each other: the same melody, two singers. Nobody
/// is ahead in it; the scores stand in the list.
class _DuelScene extends StatelessWidget {
  const _DuelScene();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.infinite,
      painter: _DuelPainter(StageTheme.of(context)),
    ),
  );
}

class _DuelPainter extends CustomPainter {
  const _DuelPainter(this.stage);
  final StageColors stage;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final floor = size.height - 40;
    JellyInk.ground(canvas, size, floor, stage);
    final half = math.min(52.0, size.width * 0.17);
    for (final side in const [-1, 1]) {
      final x = size.width / 2 + side * (half + 14);
      final shape = JellyShape(
        x - half,
        x + half,
        floor,
        math.min(floor - 8, 104),
        JellyBody()..w = -0.5 * side,
        maxRadius: 36,
      );
      canvas.drawPath(
        shape.path,
        JellyInk.fill(side < 0 ? Colors.white : JellyColors.ice),
      );
      final face = Offset(x + shape.lean * 0.7, shape.top + 44);
      paintJellyFace(
        canvas,
        face,
        1.1,
        spread: 17,
        look: face + Offset(-90.0 * side, 0),
        mouth: JellyMouth.a,
        open: 0.4,
      );
    }
  }

  @override
  bool shouldRepaint(_DuelPainter old) => old.stage != stage;
}
