import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../domain/skill_axes.dart';
import '../ui/kit.dart';

/// PROGRESS-RADAR: the top card of the Progress tab, "Ses kasların".
///
/// A short card the learner swipes sideways (design B "Halka", 2026-12-06):
/// one page per muscle with a ring and at most three figures, the next page
/// peeking at the edge, and a last page with one general reading. Every
/// figure is the axis's own, from its own source; a muscle without enough
/// data says so and how much it still waits for, never a zero. The reading
/// is a fixed rule over the figures (no AI call, no composite score).
class SkillRadarCard extends StatefulWidget {
  const SkillRadarCard({
    super.key,
    required this.axes,
    this.onAxisTap,
    this.animate = true,
  });

  final List<AxisSummary> axes;

  /// Opens the screen behind an axis, when it has one.
  final VoidCallback? Function(SkillAxis axis)? onAxisTap;

  /// Off in tests that want a still frame; reduced motion also stops it.
  final bool animate;

  @override
  State<SkillRadarCard> createState() => _SkillRadarCardState();
}

/// Page order: one page per muscle, then the general reading.
const _order = [
  SkillAxis.ear,
  SkillAxis.rhythm,
  SkillAxis.memory,
  SkillAxis.voice,
];

class _SkillRadarCardState extends State<SkillRadarCard> {
  final _pager = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _next(int count) {
    final to = (_page + 1).clamp(0, count - 1);
    if (!widget.animate || ResoniaMotion.reduced(context)) {
      _pager.jumpToPage(to);
    } else {
      _pager.animateToPage(
        to,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final byAxis = {for (final a in widget.axes) a.axis: a};
    final axes = [for (final a in _order) ?byAxis[a]];
    final count = axes.length + 1;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final on = TC.onBlock;
    // Outside: the story card (design E); inside: one ring card per muscle
    // (design B), user choice 2026-12-06.
    return Container(
      key: const Key('skill_radar'),
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 4),
      decoration: BoxDecoration(
        color: TC.block,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: TC.primaryDeep, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 3,
                        decoration: BoxDecoration(
                          color: on.withValues(alpha: i <= _page ? 1 : .3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              tr('Ses kasların', 'Your vocal muscles'),
              style: TT.h3.copyWith(color: on),
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            label: tr(
              'Ses kasları, ${_page + 1}. sayfa / $count. Sağa kaydır.',
              'Vocal muscles, page ${_page + 1} of $count. Swipe.',
            ),
            child: SizedBox(
              key: const Key('radar_swipe'),
              // 124 at normal text; the figures' own gaps need a little more
              // than their share once the text grows.
              height: 130 * scale - 6,
              child: PageView.builder(
                controller: _pager,
                itemCount: count,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ExcludeSemantics(
                    excluding: i != _page,
                    child: i < axes.length
                        ? _RingPage(
                            summary: axes[i],
                            onTap: widget.onAxisTap?.call(axes[i].axis),
                          )
                        : _SummaryPage(axes: axes),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_page + 1} / $count',
                    style: TT.small.copyWith(
                      color: on.withValues(alpha: .8),
                      fontSize: 12,
                    ),
                  ),
                ),
                if (_page < count - 1)
                  TextButton(
                    key: const Key('radar_next'),
                    style: TextButton.styleFrom(
                      foregroundColor: on,
                      minimumSize: const Size(48, 44),
                    ),
                    onPressed: () => _next(count),
                    child: Text(
                      tr('Sağa kaydır', 'Swipe'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  const SizedBox(height: 44),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One muscle: a ring with its own value and up to three figures.
class _RingPage extends StatelessWidget {
  const _RingPage({required this.summary, this.onTap});
  final AxisSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final a = s.axis;
    final v = radarValue(s);
    final span = s.rangeSemitones;
    final indicator = v != null && s.status == AxisStatus.indicator;
    final has = v != null || span != null;
    final color = indicator ? TC.amber : _ink(a);
    // The ring fill: the value itself; for Ses the span on the three-octave
    // scale; without data, how far the measurement floor is reached.
    final fill =
        v ??
        (span != null ? math.min(1.0, span / 36) : _floorProgress(s) ?? 0.0);
    final centre = v != null
        ? percent(v)
        : span != null
        ? (span / 12).toStringAsFixed(1).replaceAll('.', tr(',', '.'))
        : _floorLabel(s);
    final rows = has ? _rows(s) : const <(String, String)>[];
    return Semantics(
      button: onTap != null,
      label: '${a.title}: ${_value(s)}',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: Material(
        key: Key('radar_${a.name}'),
        color: TC.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: TC.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
            child: Row(
              children: [
                _Ring(
                  value: fill,
                  color: has ? color : TC.muted,
                  label: centre,
                  unit: span != null && v == null ? tr('oktav', 'oct') : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        style: TT.title.copyWith(color: TC.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (has)
                        for (final (label, value) in rows)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1.5),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    label,
                                    style: TT.small.copyWith(fontSize: 12.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  value,
                                  style: TT.small.copyWith(
                                    fontSize: 12.5,
                                    color: TC.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          )
                      else ...[
                        Text(
                          tr('Yeterli veri yok', 'Not enough data'),
                          key: Key('radar_nodata_${a.name}'),
                          style: TT.small.copyWith(
                            color: TC.warn,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _missing(s),
                          key: Key('radar_floor_${a.name}'),
                          style: TT.small.copyWith(fontSize: 12.5, height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({
    required this.value,
    required this.color,
    required this.label,
    this.unit,
  });
  final double value;
  final Color color;
  final String label;
  final String? unit;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 80,
    height: 80,
    child: CustomPaint(
      painter: _RingPainter(value: value, color: color, track: TC.line),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TT.title.copyWith(
                color: TC.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (unit != null)
              Text(unit!, style: TT.small.copyWith(fontSize: 11, height: 1)),
          ],
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.color,
    required this.track,
  });
  final double value;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track.withValues(alpha: .6);
    canvas.drawArc(arc, 0, math.pi * 2, false, base);
    final v = value.clamp(0.0, 1.0);
    if (v <= 0) return;
    canvas.drawArc(
      arc,
      -math.pi / 2,
      math.pi * 2 * v,
      false,
      base
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// The last page: one reading over all muscles.
class _SummaryPage extends StatelessWidget {
  const _SummaryPage({required this.axes});
  final List<AxisSummary> axes;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('radar_summary'),
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Ic.sparkles, size: 16, color: TC.primary),
            const SizedBox(width: 6),
            Text(
              tr('Genel yorum', 'Overall'),
              style: TT.small.copyWith(
                color: TC.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Text(
            overallReading(axes),
            key: const Key('radar_focus'),
            style: TT.small.copyWith(color: TC.body, height: 1.35),
            overflow: TextOverflow.fade,
          ),
        ),
      ],
    ),
  );
}

/// The exercise family that trains each axis.
StageTone axisTone(SkillAxis a) => switch (a) {
  SkillAxis.voice => StageTone.voice,
  SkillAxis.ear => StageTone.distance,
  SkillAxis.rhythm => StageTone.rhythm,
  SkillAxis.memory => StageTone.writing,
};

Color _ink(SkillAxis a) => familyTint(axisTone(a)).$2;

String _delta(int? d) => d == null
    ? '—'
    : d == 0
    ? tr('aynı', 'same')
    : '${d > 0 ? '+' : '−'}${d.abs()} ${tr('puan', 'pts')}';

/// At most three figures beside the ring.
List<(String, String)> _rows(AxisSummary s) => switch (s.axis) {
  SkillAxis.ear => [
    (tr('cevap', 'answers'), '${s.answers}'),
    (
      tr('bu hafta', 'this week'),
      s.thisWeek == null ? '—' : percent(s.thisWeek!),
    ),
    (tr('geçen haftaya göre', 'vs last week'), _delta(s.weekDelta)),
  ],
  SkillAxis.voice => [
    (
      tr('yarım ses', 'semitones'),
      s.rangeSemitones == null ? '—' : '${s.rangeSemitones}',
    ),
    (tr('kaynak', 'source'), tr('aralık testi', 'range test')),
  ],
  _ =>
    s.source == AxisSource.practiceLadder
        ? [
            for (final st in s.steps.take(3))
              (st.name, tr('basamak ${st.level}', 'step ${st.level}')),
          ]
        : [
            (tr('mikrofon turu', 'mic rounds'), '${s.rounds}'),
            (tr('geçen haftaya göre', 'vs last week'), _delta(s.weekDelta)),
            (tr('geçen aya göre', 'vs last month'), _delta(s.monthDelta)),
          ],
};

/// How far an empty muscle is from its measurement floor, 0–1, or null when
/// it has no partial data.
double? _floorProgress(AxisSummary s) {
  if (s.axis == SkillAxis.ear && s.answers > 0) {
    return math.min(1.0, s.answers / axisAnswerFloor);
  }
  if (s.rounds > 0) return math.min(1.0, s.rounds / axisRoundFloor);
  return null;
}

String _floorLabel(AxisSummary s) {
  if (s.axis == SkillAxis.ear && s.answers > 0) {
    return '${s.answers}/$axisAnswerFloor';
  }
  if (s.rounds > 0) return '${s.rounds}/$axisRoundFloor';
  return '—';
}

/// What an empty muscle still waits for, in a few words.
String _missing(AxisSummary s) {
  if (s.axis == SkillAxis.ear && s.answers > 0) {
    final left = axisAnswerFloor - s.answers;
    return tr(
      '${s.answers}/$axisAnswerFloor cevap · $left cevap daha',
      '${s.answers}/$axisAnswerFloor answers · $left more',
    );
  }
  if (s.rounds > 0 && s.rounds < axisRoundFloor) {
    final left = axisRoundFloor - s.rounds;
    return tr(
      '${s.rounds}/$axisRoundFloor tur · $left tur daha',
      '${s.rounds}/$axisRoundFloor rounds · $left more',
    );
  }
  return _howTo(s.axis);
}

/// What fills an empty muscle: the exercise to do, in a few words.
String _howTo(SkillAxis a) => switch (a) {
  SkillAxis.voice => tr(
    'Ses aralığı testiyle açılır',
    'Fill it with the range test',
  ),
  SkillAxis.ear => tr(
    'Dinleme turlarıyla açılır',
    'Fill it with listening rounds',
  ),
  SkillAxis.rhythm => tr('Ritim tekrarıyla açılır', 'Fill it with rhythm echo'),
  SkillAxis.memory => tr(
    'Melodi tekrarıyla açılır',
    'Fill it with melody echo',
  ),
};

/// The one general reading on the last page. A fixed rule over the axes'
/// own figures: the same input always gives the same words; no AI call and
/// no composite score. At most three short sentences.
@visibleForTesting
String overallReading(List<AxisSummary> axes) {
  final focus = radarFocus(axes);
  final measured = [
    for (final a in axes)
      if (radarValue(a) != null) a,
  ];
  final parts = <String>[];
  final span = [for (final a in axes) ?a.rangeSemitones].firstOrNull;
  if (focus == null) {
    parts.add(
      span == null
          ? tr(
              'Henüz ölçülen kasın yok. Bir dinleme turuyla başla.',
              'Nothing measured yet. Start with a listening round.',
            )
          : tr(
              'Ses aralığın $span yarım ses. Kulak, Ritim ve Hafıza için '
                  'henüz veri yok; bir dinleme turuyla başla.',
              'Your range is $span semitones. Ear, Rhythm and Memory have '
                  'no data yet; start with a listening round.',
            ),
    );
  } else if (measured.length == 1) {
    parts.add(
      tr(
        'Şimdilik yalnız ${focus.axis.title} ölçüldü: ${percent(focus.value)}.',
        'Only ${focus.axis.title} is measured so far: ${percent(focus.value)}.',
      ),
    );
  } else {
    final best = measured.reduce(
      (a, b) => radarValue(a)! >= radarValue(b)! ? a : b,
    );
    parts.add(
      tr(
        'En güçlü kasın ${best.axis.title} (${percent(radarValue(best)!)}); '
            'en çok gelişebilecek kasın ${focus.axis.title} '
            '(${percent(focus.value)}).',
        'Strongest: ${best.axis.title} (${percent(radarValue(best)!)}); '
            'most room: ${focus.axis.title} (${percent(focus.value)}).',
      ),
    );
  }
  for (final a in measured) {
    final d = a.weekDelta;
    if (d == null || d.abs() < 5) continue;
    parts.add(
      d > 0
          ? tr(
              '${a.axis.title} geçen haftaya göre $d puan arttı.',
              '${a.axis.title} is up $d points on last week.',
            )
          : tr(
              '${a.axis.title} geçen haftaya göre ${d.abs()} puan düştü.',
              '${a.axis.title} is down ${d.abs()} points on last week.',
            ),
    );
    break;
  }
  if (measured.any((a) => a.status == AxisStatus.indicator)) {
    parts.add(
      tr(
        'Mikrofon turları gösterge; sınav notu değil.',
        'Microphone rounds are an indicator, not a mark.',
      ),
    );
  } else {
    final empty = axes.where(
      (a) => radarValue(a) == null && a.rangeSemitones == null,
    );
    if (empty.isNotEmpty && focus != null) {
      final e = empty.first;
      parts.add(
        tr(
          '${e.axis.title} için henüz veri yok.',
          'No data yet for ${e.axis.title}.',
        ),
      );
    }
  }
  return parts.take(3).join(' ');
}

/// The 0–1 value an axis is drawn at, or null when it has none.
///
/// Kulak: measured first-try accuracy. Ritim/Hafıza: the microphone match
/// rate (an indicator). Ses: null, a semitone span is not a 0–1 score.
@visibleForTesting
double? radarValue(AxisSummary a) => switch (a.status) {
  AxisStatus.measured => a.accuracy,
  AxisStatus.indicator when a.rangeSemitones == null => a.accuracy,
  _ => null,
};

/// The axis with the lowest value of its own: the one to work on next.
/// A pick, not a score; null while no axis has a value.
@visibleForTesting
({SkillAxis axis, double value, AxisSummary summary})? radarFocus(
  List<AxisSummary> axes,
) {
  ({SkillAxis axis, double value, AxisSummary summary})? pick;
  for (final a in axes) {
    final v = radarValue(a);
    if (v == null) continue;
    if (pick == null || v < pick.value) {
      pick = (axis: a.axis, value: v, summary: a);
    }
  }
  return pick;
}

/// Short value for the screen reader: its own number and unit, or why
/// there is none.
String _value(AxisSummary a) {
  if (a.rangeSemitones case final n?) {
    return tr('$n yarım ses', '$n semitones');
  }
  if (radarValue(a) case final v?) return percent(v);
  return tr('ölçülmedi', 'not measured');
}
