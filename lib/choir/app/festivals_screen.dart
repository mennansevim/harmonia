import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../trainer/ui/kit.dart';
import '../data/festival_seed.dart';
import '../domain/festival.dart';
import '../online/online_choir_controller.dart';
import 'choir_scope.dart';
import 'choir_text.dart';

/// Choir › Festivals (STRAT-03 Faz 6): open calls first, by region. Each
/// card summarises, links to the official page and says when and how it was
/// last checked. Bundled entries work offline; the server's replace them.
class FestivalsScreen extends StatefulWidget {
  const FestivalsScreen({super.key, this.now, this.openUrl});

  /// Today, for tests; the choir store's clock otherwise.
  final DateTime? now;
  final Future<bool> Function(Uri url)? openUrl;

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  FestivalRegion? _region;
  List<Festival> _all = bundledFestivals();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadServer());
  }

  Future<void> _loadServer() async {
    final online = OnlineChoirScope.maybeOf(context);
    if (online == null) return;
    try {
      final server = await online.backend.festivals();
      if (mounted && server.isNotEmpty) {
        setState(() => _all = mergeFestivals(bundledFestivals(), server));
      }
    } catch (_) {
      // Offline or refused: the bundled guide stays.
    }
  }

  String _date(DateTime d) => MaterialLocalizations.of(
    context,
  ).formatMediumDate(DateTime(d.year, d.month, d.day));

  Future<void> _open(Festival f) async {
    final url = Uri.parse(f.officialUrl);
    final open =
        widget.openUrl ??
        OnlineChoirScope.maybeOf(context)?.openUrl ??
        (u) => launchUrl(u, mode: LaunchMode.externalApplication);
    await open(url);
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final now =
        widget.now ?? ChoirScope.maybeOf(context)?.store.now ?? DateTime.now();
    final shown = festivalGuide(_all, now, region: _region);
    final regions = [
      for (final r in FestivalRegion.values)
        if (_all.any((f) => f.region == r)) r,
    ];
    return ChoirPage(
      title: text.festivals,
      crumb: text.tabLabel,
      children: [
        AppCard(
          color: TC.primarySoft,
          child: Text(text.festivalsNote, style: TT.small),
        ),
        const SizedBox(height: 12),
        Wrap(
          children: [
            for (final r in <FestivalRegion?>[null, ...regions])
              Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: ChoiceChip(
                  key: Key('festival_region_${r?.name ?? 'all'}'),
                  label: Text(text.festivalRegion(r)),
                  selected: _region == r,
                  // On the dark selected colour the label is white.
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _region == r ? Colors.white : TC.ink,
                  ),
                  onSelected: (_) => setState(() => _region = r),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (shown.isEmpty) Text(text.noFestivals, style: TT.small),
        for (final f in shown) _card(f, now, text),
      ],
    );
  }

  Widget _watch(Festival f, CT text) {
    final store = ChoirScope.of(context).store;
    final on = store.watchedFestivals.containsKey(f.id);
    return Row(
      children: [
        Expanded(
          child: Text(
            on ? text.reminderOn : text.reminderNeedsNotifications,
            style: TT.small.copyWith(fontSize: 11),
          ),
        ),
        Switch(
          key: Key('festival_watch_${f.id}'),
          value: on,
          onChanged: (v) async {
            await store.watchFestival(f, on: v);
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }

  Widget _card(Festival f, DateTime now, CT text) {
    final days = f.daysToApply(now);
    final status = days != null
        ? text.applyDaysLeft(days)
        : f.applyBy != null
        ? text.applyClosed
        : text.applyUnknown;
    final summary = text.en ? f.summaryEn : f.summaryTr;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        key: Key('festival_${f.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(f.name, style: TT.title),
            const SizedBox(height: 2),
            Text(
              [
                '${f.city}, ${f.countryCode}',
                text.festivalKind(f.kind),
                if (f.startsOn != null)
                  f.endsOn == null
                      ? _date(f.startsOn!)
                      : '${_date(f.startsOn!)} – ${_date(f.endsOn!)}',
              ].join(' · '),
              style: TT.small,
            ),
            const SizedBox(height: 8),
            Text(
              status,
              key: Key('festival_status_${f.id}'),
              style: TT.small.copyWith(
                color: days != null ? TC.primary : TC.muted,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (f.applyBy != null)
              Text(text.applyBy(_date(f.applyBy!)), style: TT.small),
            if (f.earlyApplyBy != null && f.earlyApplyBy!.isAfter(now))
              Text(text.earlyBy(_date(f.earlyApplyBy!)), style: TT.small),
            if (summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(summary, style: TT.body),
            ],
            const SizedBox(height: 6),
            Text(
              text.checked(_date(f.checkedOn), f.check),
              style: TT.small.copyWith(color: TC.muted, fontSize: 11),
            ),
            if (f.isStale(now))
              Text(
                text.festivalStale,
                key: Key('festival_stale_${f.id}'),
                style: TT.small.copyWith(color: TC.coralDeep, fontSize: 11),
              ),
            if (days != null && ChoirScope.maybeOf(context) != null)
              _watch(f, text),
            const SizedBox(height: 10),
            SoftButton(label: text.openOfficial, onPressed: () => _open(f)),
          ],
        ),
      ),
    );
  }
}
