import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/koro/range_insight.dart';
import 'package:resonia/trainer/koro/range_score.dart';

void main() {
  test('uses the published reference bands at each boundary', () {
    String headline(int s) =>
        RangeInsight(semitones: s, matchedNotes: 4).headline;
    expect(headline(11), 'Güzel bir başlangıç!');
    expect(headline(12), 'Harika bir sonuç!');
    expect(headline(18), 'Harika bir sonuç!');
    expect(headline(19), 'Etkileyici!');
    expect(headline(22), 'Etkileyici!');
    expect(headline(23), 'Olağanüstü!');
  });

  test('narrower ranges get a larger, labelled growth estimate', () {
    var lastMax = 1 << 30;
    for (final band in RangeBand.values) {
      final g = estimatedGrowth(band);
      expect(g.min, greaterThan(0));
      expect(g.max, greaterThanOrEqualTo(g.min));
      expect(g.max, lessThanOrEqualTo(lastMax));
      lastMax = g.max;
    }
  });

  test('copy praises, states octaves and never invents a percentile', () {
    for (final s in [5, 14, 20, 26]) {
      final i = RangeInsight(semitones: s, matchedNotes: 4);
      final all = [
        i.headline,
        i.octaveLine,
        i.comparison,
        i.growthLine,
        i.disclaimer,
      ].join(' ').toLowerCase();
      expect(all, isNot(contains('%')));
      expect(all, isNot(contains('türkiye')));
      expect(all, isNot(contains('altında')));
      expect(
        i.octaveLine,
        contains((s / 12).toStringAsFixed(1).replaceAll('.', ',')),
      );
      expect(i.growthLine, contains('tahminen'));
    }
    // The narrowest band leads with a real strength, not a comparison.
    expect(
      RangeInsight(semitones: 7, matchedNotes: 5).comparison,
      contains('5 notayı'),
    );
    // 16 semitones + 3–5 → 1.6–1.8 octaves.
    expect(
      RangeInsight(semitones: 16, matchedNotes: 9).growthLine,
      contains('+3–5 yarım ses kazanabilirsin: yaklaşık 1,6–1,8 oktav'),
    );
  });
}
