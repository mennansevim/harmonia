import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../application/ranking/ranking_backend.dart';
import '../../application/ranking/ranking_controller.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/learning_package.dart';
import '../ui/kit.dart';
import 'duel_screen.dart';
import 'rank_texts.dart';
import 'ranking_scope.dart';

/// The step title of a board's exercise, or the plain id.
String _boardTitle(String board) {
  final id = board.split(':')[1];
  for (final l in programmeLevels) {
    for (final s in l.steps) {
      if (!s.isCheck && s.task!.exerciseId.toLowerCase() == id) return s.title;
    }
  }
  return id;
}

DateTime _mondayOf(DateTime now) {
  final d = DateTime(now.year, now.month, now.day);
  return d.subtract(Duration(days: d.weekday - 1));
}

/// Rankings and friends: join with a nickname (what is shared is said
/// first), the friend code, this week's league by XP, friends, and leaving
/// (which deletes everything on the server).
class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  final _nick = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  bool _friendsOnly = false;
  Future<BoardStanding?>? _week;
  Future<List<RankingFriend>?>? _friends;
  String? _note;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _nick.dispose();
    _code.dispose();
    super.dispose();
  }

  RankingController? get _c => RankingScope.maybeRead(context);

  Future<void> _refresh() async {
    final c = _c;
    if (c == null || !mounted) return;
    await c.refreshProfile();
    if (!mounted || !c.canRank) {
      if (mounted) setState(() {});
      return;
    }
    final store = TrainerScope.read(context).store;
    final monday = _mondayOf(store.now);
    await c.reportWeek(monday, store.weeklyXp());
    if (!mounted) return;
    setState(() {
      _week = c.weekStanding(monday, friendsOnly: _friendsOnly);
      _friends = c.friends();
    });
  }

  Future<void> _join() async {
    final c = _c;
    if (c == null) return;
    setState(() => _busy = true);
    final ok = await c.join(_nick.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = ok ? null : rankingErrorText(c.lastError ?? 'offline', tr);
    });
    if (ok) await _refresh();
  }

  Future<void> _addFriend() async {
    final c = _c;
    if (c == null || _code.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final f = await c.addFriend(_code.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = f == null
          ? rankingErrorText(c.lastError ?? 'offline', tr)
          : tr(
              '${f.nickname} arkadaşın oldu.',
              '${f.nickname} is now a friend.',
            );
      if (f != null) _code.clear();
    });
    if (f != null) await _refresh();
  }

  Future<void> _leave() async {
    final c = _c;
    if (c == null) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Sıralamadan ayrıl?', 'Leave the rankings?')),
        content: Text(
          tr(
            'Takma adın, bütün skorların, haftalık XP kayıtların ve '
                'arkadaşlıkların sunucudan silinir. Cihazındaki en iyi '
                'sonuçların kalır.',
            'Your nickname, every score, weekly XP and friendship are '
                'deleted from the server. Your bests on this device stay.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Vazgeç', 'Cancel')),
          ),
          TextButton(
            key: const Key('rank_leave_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Ayrıl ve sil', 'Leave and delete')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    final ok = await c.leave();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _week = null;
      _friends = null;
      _note = ok
          ? tr('Sıralamadan ayrıldın.', 'You left the rankings.')
          : rankingErrorText(c.lastError ?? 'offline', tr);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = RankingScope.maybeOf(context);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            CrumbBar(
              crumb: trCaps(tr('Gelişim / Sıralama', 'Progress / Rankings')),
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  PageTitle(
                    tr('Sıralama ve arkadaşlar', 'Rankings and friends'),
                    subtitle: tr(
                      'Önce doğruluk, eşitlikte cevap süresi. Ölçütler ve '
                          'seviyeler sıralamadan etkilenmez.',
                      'Accuracy first, then answer time. Criteria and '
                          'levels are not affected by rankings.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_note != null) ...[
                    Text(_note!, key: const Key('rank_note'), style: TT.small),
                    const SizedBox(height: 8),
                  ],
                  ...?_body(c),
                  const SizedBox(height: 16),
                  if (c != null) _bests(c),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget>? _body(RankingController? c) {
    if (c == null || c.backend == null) {
      return [
        Text(
          tr(
            'Bu sürümde paylaşılan sıralama kapalı; en iyi sonuçların '
                'cihazında tutuluyor.',
            'Shared rankings are off in this version; your bests are kept '
                'on this device.',
          ),
          style: TT.body,
        ),
      ];
    }
    if (!c.online) {
      return [
        Text(
          tr(
            'Sıralama ve arkadaşlar için hesabınla giriş yapmış olman '
                'gerekir. 18 yaş altında veli onayı da gerekir.',
            'Rankings and friends need you signed in; under 18 a parent '
                'also confirms.',
          ),
          key: const Key('rank_signed_out'),
          style: TT.body,
        ),
      ];
    }
    if (!c.joined) return _joinForm();
    return _joined(c);
  }

  List<Widget> _joinForm() => [
    AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Takma adla katıl', 'Join with a nickname'), style: TT.h3),
          const SizedBox(height: 6),
          Text(
            tr(
              'Paylaşılan: seçtiğin takma ad, egzersiz adı, doğru/toplam '
                  'sayısı, toplam cevap süresi ve haftalık XP. Paylaşılmayan: '
                  'adın, e-postan, sesin ve kayıtların. İstediğin an ayrılıp '
                  'hepsini silebilirsin.',
              'Shared: your nickname, the exercise, correct/total, total '
                  'answer time and weekly XP. Not shared: your name, e-mail, '
                  'voice or recordings. Leave any time to delete it all.',
            ),
            style: TT.small,
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('rank_nickname'),
            controller: _nick,
            maxLength: 20,
            decoration: InputDecoration(
              labelText: tr('Takma ad', 'Nickname'),
              helperText: tr('3–20 karakter', '3–20 characters'),
            ),
          ),
          const SizedBox(height: 8),
          BigButton(
            key: const Key('rank_join_submit'),
            label: tr('Katıl', 'Join'),
            busy: _busy,
            onPressed: _busy ? null : _join,
          ),
        ],
      ),
    ),
  ];

  List<Widget> _joined(RankingController c) => [
    AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.profile!.nickname, style: TT.h3),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  tr(
                    'Arkadaş kodun: ${c.profile!.friendCode}',
                    'Your friend code: ${c.profile!.friendCode}',
                  ),
                  key: const Key('rank_friend_code'),
                  style: TT.body,
                ),
              ),
              IconButton(
                tooltip: tr('Kopyala', 'Copy'),
                icon: Icon(Ic.copy, color: TC.muted),
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: c.profile!.friendCode),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    const SizedBox(height: 12),
    _weekCard(),
    const SizedBox(height: 12),
    _friendsCard(),
    if (c.canDuel) ...[
      const SizedBox(height: 16),
      BigButton(
        key: const Key('rank_open_duel'),
        label: tr('Ezgi düellosu', 'Melody duel'),
        icon: Ic.micVocal,
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const DuelScreen())),
      ),
    ],
    const SizedBox(height: 12),
    SoftButton(
      key: const Key('rank_leave'),
      label: tr('Sıralamadan ayrıl', 'Leave the rankings'),
      onPressed: _busy ? null : _leave,
    ),
  ];

  Widget _weekCard() => AppCard(
    key: const Key('rank_week'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Ic.flame, size: 18, color: TC.streak),
            const SizedBox(width: 8),
            Expanded(
              child: Text(tr('Haftalık lig', 'Weekly league'), style: TT.h3),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(tr('Herkes', 'Everyone'))),
            ButtonSegment(
              value: true,
              label: Text(tr('Arkadaşlar', 'Friends')),
            ),
          ],
          selected: {_friendsOnly},
          onSelectionChanged: (v) {
            setState(() => _friendsOnly = v.first);
            _refresh();
          },
        ),
        const SizedBox(height: 8),
        FutureBuilder<BoardStanding?>(
          future: _week,
          builder: (context, snap) {
            final s = snap.data;
            if (snap.connectionState != ConnectionState.done) {
              return Text(tr('Yükleniyor…', 'Loading…'), style: TT.small);
            }
            if (s == null) {
              return Text(
                rankingErrorText(_c?.lastError ?? 'offline', tr),
                style: TT.small,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (s.myRank != null)
                  Text(
                    standingLine(s.myRank!, s.count, friends: _friendsOnly),
                    style: TT.title,
                  ),
                for (final e in s.top)
                  Text(
                    '${e.rank}. ${e.me ? tr('Sen', 'You') : e.nickname} · '
                    '${e.xp ?? 0} XP',
                    style: TT.small.copyWith(
                      fontWeight: e.me ? FontWeight.w700 : null,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _friendsCard() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('Arkadaşlar', 'Friends'), style: TT.h3),
        const SizedBox(height: 6),
        FutureBuilder<List<RankingFriend>?>(
          future: _friends,
          builder: (context, snap) {
            final list = snap.data ?? const <RankingFriend>[];
            if (list.isEmpty) {
              return Text(
                tr(
                  'Henüz arkadaşın yok. Kodunu paylaş ya da bir kod ekle.',
                  'No friends yet. Share your code or add one.',
                ),
                style: TT.small,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in list)
                  Row(
                    children: [
                      Expanded(child: Text(f.nickname, style: TT.body)),
                      TextButton(
                        onPressed: () async {
                          await _c?.removeFriend(f.friendCode);
                          await _refresh();
                        },
                        child: Text(tr('Çıkar', 'Remove')),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('rank_add_code'),
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: tr('Arkadaş kodu', 'Friend code'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('rank_add_friend'),
              tooltip: tr('Ekle', 'Add'),
              icon: Icon(Ic.userPlus, color: TC.primary),
              onPressed: _busy ? null : _addFriend,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _bests(RankingController c) {
    final rows = c.best.entries.where((e) => e.key.startsWith('ex:')).toList()
      ..sort((a, b) => b.value.at.compareTo(a.value.at));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Cihazındaki en iyilerin', 'Your bests on this device'),
            style: TT.h3,
          ),
          const SizedBox(height: 6),
          if (rows.isEmpty)
            Text(
              tr(
                'Bir dinleme turu bitirince burada görünür.',
                'Finish a listening round to see it here.',
              ),
              style: TT.small,
            ),
          for (final e in rows.take(12))
            Text(
              '${_boardTitle(e.key)} · ${attemptText(e.value)}',
              style: TT.small,
            ),
        ],
      ),
    );
  }
}
