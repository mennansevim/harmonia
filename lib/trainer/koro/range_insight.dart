import '../../domain/lang.dart';

import 'range_score.dart';

/// Where a measured range width sits against the published reference spans
/// already used by [rangeBandOf] (JSHR 1972; Berkowska 2013: untrained
/// adults average about 18.5 semitones), told in encouraging words
/// (RANGE-INSIGHT, user decision 24 November 2026: honest reference +
/// positive language; no numeric percentile and no Türkiye or world claim,
/// because no such distribution data exists). Width only: never a voice
/// type or a skill grade, never part of a score, and never "below average".

/// The estimated extra width after 8–12 weeks of regular practice, in
/// semitones. A product heuristic (not a benchmark): shown with "tahminen",
/// never stored or scored; narrower ranges usually grow faster.
({int min, int max}) estimatedGrowth(RangeBand band) => switch (band) {
  RangeBand.narrow => (min: 4, max: 7),
  RangeBand.typical => (min: 3, max: 5),
  RangeBand.wide => (min: 2, max: 4),
  RangeBand.singer => (min: 1, max: 3),
};

/// The encouraging words for one valid, microphone-measured result.
class RangeInsight {
  RangeInsight({required this.semitones, required this.matchedNotes})
    : band = rangeBandOf(semitones);

  final int semitones;
  final int matchedNotes;
  final RangeBand band;

  double get octaves => semitones / 12;

  String get headline => switch (band) {
    RangeBand.narrow => tr('Güzel bir başlangıç!', 'A great start!'),
    RangeBand.typical => tr('Harika bir sonuç!', 'A great result!'),
    RangeBand.wide => tr('Etkileyici!', 'Impressive!'),
    RangeBand.singer => tr('Olağanüstü!', 'Outstanding!'),
  };

  String get comparison => switch (band) {
    RangeBand.narrow => tr(
      '$matchedNotes notayı net tutturdun. Herkesin sesi bir yerden başlar; dar bir aralık egzersizle en hızlı genişleyen aralıktır.',
      'You matched $matchedNotes notes cleanly. Every voice starts somewhere; a narrow range is the one that grows fastest with practice.',
    ),
    RangeBand.typical => tr(
      'Aralığın, şarkı eğitimi almamış yetişkinlerin çoğuyla aynı seviyede; bu, çoğu popüler şarkıyı söylemeye yeter.',
      'Your range is on par with most adults without vocal training; enough for most popular songs.',
    ),
    RangeBand.wide => tr(
      'Aralığın, şarkı eğitimi almamış yetişkinlerin ortalamasının üzerinde.',
      'Your range is above the average of adults without vocal training.',
    ),
    RangeBand.singer => tr(
      'Aralığın, şarkıcıların ortalama aralığına ulaşıyor.',
      'Your range reaches the average span of singers.',
    ),
  };

  String get octaveLine => tr(
    'Yaklaşık ${octaves.toStringAsFixed(1).replaceAll('.', ',')} oktavlık bir sesin var.',
    'Your voice spans about ${octaves.toStringAsFixed(1)} octaves.',
  );

  String get growthLine {
    final g = estimatedGrowth(band);
    final from = ((semitones + g.min) / 12).toStringAsFixed(1);
    final to = ((semitones + g.max) / 12).toStringAsFixed(1);
    final trFrom = from.replaceAll('.', ',');
    final trTo = to.replaceAll('.', ',');
    return tr(
      'Haftada 3–4 gün egzersizle 8–12 haftada tahminen +${g.min}–${g.max} yarım ses kazanabilirsin: yaklaşık $trFrom–$trTo oktav.',
      'With practice 3–4 days a week, you could gain an estimated +${g.min}–${g.max} semitones in 8–12 weeks: about $from–$to octaves.',
    );
  }

  String get disclaimer => tr(
    'Karşılaştırma genel yetişkin referansıdır, ses tipini söylemez. Gelişim tahmindir, kişiden kişiye değişir.',
    'The comparison is a general adult reference, not a voice type. Growth is an estimate and varies from person to person.',
  );
}
