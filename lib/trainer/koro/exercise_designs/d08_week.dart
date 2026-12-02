import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../state/trainer_store.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 08 · Haftalık şerit — original reading of the Geniuses kit's Home: a
/// blue greeting header, then a white card with the month and a seven-day
/// strip. Today is filled; a day with stored practice gets a dot. Below,
/// today's plan as a timeline.
class ExerciseDesignWeek extends StatelessWidget {
  const ExerciseDesignWeek({super.key});

  static const _trDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  static const _enDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _trMonths = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  static const _enMonths = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final store = deck.store;
    final now = store.now;
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final stage = TC.primary;
    final onStage = TC.contrastOn(stage);
    final plan = [
      ...deck.practice.where((e) => e.category == ExerciseArea.voice),
      ...deck.lessons,
      ...deck.practice.where((e) => e.category != ExerciseArea.voice),
    ];
    return ColoredBox(
      color: TC.canvas,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: stage,
            padding: EdgeInsets.fromLTRB(
              24,
              MediaQuery.paddingOf(context).top + 24,
              24,
              64,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: -70,
                  top: -60,
                  child: CircleAvatar(radius: 70, backgroundColor: TC.coral),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Merhaba,', 'Hello,'),
                      style: TT.h1.copyWith(color: onStage, fontSize: 36),
                    ),
                    Text(
                      tr('bugün ne çalışalım?', 'what shall we practise?'),
                      style: TT.h2.copyWith(color: onStage),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -40),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
              decoration: BoxDecoration(
                color: TC.card,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: TC.cardShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    tr(_trMonths[now.month - 1], _enMonths[now.month - 1]),
                    style: TT.title.copyWith(color: TC.primary),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: _Day(
                            name: tr(_trDays[i], _enDays[i]),
                            day: monday.add(Duration(days: i)),
                            today: monday.add(Duration(days: i)) == today,
                            practised:
                                (store
                                        .days[dayKey(
                                          monday.add(Duration(days: i)),
                                        )]
                                        ?.sessions ??
                                    0) >
                                0,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DesignSection(tr('Bugünün akışı', 'Today\'s flow'), top: 0),
                _Step(
                  key: const Key('lib_continue_go'),
                  icon: Ic.bookOpen,
                  title: deck.cont.title,
                  subtitle: deck.cont.detail,
                  onTap: () => deck.cont.open(context),
                  lead: true,
                ),
                if (deck.due > 0)
                  _Step(
                    key: const Key('lib_review'),
                    icon: Ic.repeat,
                    title: tr('Tekrar', 'Review'),
                    subtitle: tr(
                      '${deck.due} kart hazır',
                      '${deck.due} cards ready',
                    ),
                    onTap: () => openReview(context),
                  ),
                DesignSection(tr('Tüm egzersizler', 'All exercises')),
                for (final e in plan)
                  _Step(
                    key: e.key,
                    icon: e.icon,
                    title: e.title,
                    subtitle: e.subtitle,
                    tag: e.tag,
                    onTap: e.onTap,
                  ),
                DesignSection(tr('Sınav ve ölçüm', 'Exam and measuring')),
                ExamAndRange(deck: deck),
                DesignFooter(showNote: deck.unfinishedCount > 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.name,
    required this.day,
    required this.today,
    required this.practised,
  });
  final String name;
  final DateTime day;
  final bool today;
  final bool practised;
  @override
  Widget build(BuildContext context) {
    final fg = today ? TC.contrastOn(TC.primary) : TC.primary;
    return Semantics(
      label:
          '$name ${day.day}${practised ? tr(', çalışıldı', ', practised') : ''}',
      selected: today,
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: today ? TC.primary : null,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            children: [
              FittedBox(
                child: Text(
                  name,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${day.day}',
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: practised
                      ? (today ? fg : TC.coral)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tag,
    this.lead = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? tag;
  final VoidCallback onTap;
  final bool lead;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 26,
          child: Column(
            children: [
              const SizedBox(height: 18),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: lead ? TC.coral : TC.card,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: lead ? TC.coral : TC.primary,
                    width: 2,
                  ),
                ),
              ),
              Expanded(child: Container(width: 2, color: TC.line)),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Tappable(
              onTap: onTap,
              color: lead ? TC.primarySoft : TC.card,
              radius: 16,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(icon, color: TC.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TT.title),
                          Text(subtitle, style: TT.small),
                        ],
                      ),
                    ),
                    if (tag != null) ...[
                      const SizedBox(width: 6),
                      StatusTag(tag!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
