import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../domain/league.dart';
import '../online/online_section.dart' show runOnline;
import 'choir_scope.dart';
import 'choir_text.dart';

/// What a singer would report for this week, read from their own record.
typedef WeekEvidence = ({int days, int? accuracy}) Function();

/// Choir › Weekly league (STRAT-03 Faz 5a). The conductor switches it on and
/// sets the shared goal; singers choose to share their week. Practice days
/// only; nothing here measures a voice.
class LeagueScreen extends StatefulWidget {
  const LeagueScreen({super.key, required this.choirId, this.evidence});
  final String choirId;

  /// Null where the trainer is absent: the singer can then only read.
  final WeekEvidence? evidence;

  @override
  State<LeagueScreen> createState() => _LeagueScreenState();
}

class _LeagueScreenState extends State<LeagueScreen> {
  var _busy = false;

  Future<void> _run(Future<void> Function() call) async {
    setState(() => _busy = true);
    await runOnline(context, call);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(widget.choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final conductor = store.isConductor(choir);
    final league = store.leagueOf(choir.id);
    final on = league?.enabled ?? false;
    final goal = league?.goalDays ?? 50;
    final week = weekStartOf(store.now);
    final members = [
      for (final m in store.members)
        if (m.choirId == choir.id) m,
    ];
    final weeks = store.visibleWeeks(choir.id);
    final done = choirDays(weeks: weeks, members: members, weekStart: week);
    final parts = partLeague(weeks: weeks, members: members, weekStart: week);
    final best = weekBest(weeks: weeks, members: members, weekStart: week);
    final me = store.meIn(choir.id);
    final singer = me != null && me.isSinger && me.part != null;
    final mine = store.myWeek(choir.id, week);
    final evidence = widget.evidence?.call();

    void setLeague(bool enabled, int goalDays) => _run(
      () => store.setLeague(choir.id, enabled: enabled, goalDays: goalDays),
    );

    return ChoirPage(
      title: text.league,
      crumb: choir.name,
      children: [
        AppCard(
          color: TC.primarySoft,
          child: Text(text.leagueNote, style: TT.small),
        ),
        const SizedBox(height: 12),
        if (conductor) ...[
          SwitchListTile(
            key: const Key('league_switch'),
            contentPadding: EdgeInsets.zero,
            title: Text(text.leagueSwitch, style: TT.title),
            value: on,
            onChanged: _busy ? null : (v) => setLeague(v, goal),
          ),
          Row(
            children: [
              Expanded(child: Text(text.leagueGoal(goal), style: TT.body)),
              IconButton(
                key: const Key('league_goal_down'),
                icon: const Icon(Ic.minus),
                onPressed: _busy || goal <= 10
                    ? null
                    : () => setLeague(on, goal - 10),
              ),
              IconButton(
                key: const Key('league_goal_up'),
                icon: const Icon(Ic.plus),
                onPressed: _busy ? null : () => setLeague(on, goal + 10),
              ),
            ],
          ),
        ],
        if (!on)
          Text(text.leagueOff, key: const Key('league_off'), style: TT.small)
        else ...[
          // Figma 93: the weekly goal is a dark hero with the count in lime.
          HeroCard(
            key: const Key('league_goal'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(text.leagueGoal(goal), style: TT.heroCaps),
                const SizedBox(height: 12),
                Text(
                  '$done / $goal',
                  style: TT.display.copyWith(color: TC.sun, fontSize: 40),
                ),
                const SizedBox(height: 12),
                ProgressBar(
                  value: (done / goal).clamp(0, 1).toDouble(),
                  color: TC.sun,
                  track: TC.heroTrack,
                  height: 6,
                ),
                const SizedBox(height: 8),
                Text(
                  text.leagueProgress(done, goal),
                  style: const TextStyle(color: TC.heroMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (singer && evidence != null) ...[
            const SizedBox(height: 12),
            Text(
              text.myWeekLine(evidence.days, evidence.accuracy),
              key: const Key('league_my_week'),
              style: TT.body,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('league_share_week'),
              onPressed: _busy
                  ? null
                  : () => _run(
                      () => store.reportWeek(
                        choir.id,
                        days: evidence.days,
                        accuracy: evidence.accuracy,
                      ),
                    ),
              child: Text(mine == null ? text.shareWeek : text.weekShared),
            ),
          ],
          Caption(text.caps(text.partLeague)),
          if (parts.isEmpty) Text(text.noReports, style: TT.small),
          for (final p in parts)
            ChoirRow(
              key: Key('league_part_${p.part.name}'),
              icon: p.rank == 1 ? Ic.trophy : Ic.users,
              title: '${p.rank}. ${text.partName(p.part)}',
              subtitle: text.partLine(p.averageDays, p.reporters),
            ),
          if (best.isNotEmpty) ...[
            Caption(text.caps(text.weekBestTitle)),
            Text(text.weekBestRule, style: TT.small),
            const SizedBox(height: 8),
            for (final e in best.entries)
              ChoirRow(
                key: Key('league_best_${e.key.name}'),
                icon: Ic.award,
                title: text.weekBestOf(e.key),
                subtitle: [for (final m in e.value) m.displayName].join(', '),
              ),
          ],
          if (store.inLeague(choir.id))
            TextLink(
              text.leaveLeagueLink,
              onTap: _busy
                  ? () {}
                  : () => _run(() => store.leaveLeague(choir.id)),
            ),
        ],
      ],
    );
  }
}
