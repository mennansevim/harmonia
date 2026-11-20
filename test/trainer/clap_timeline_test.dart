import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/clap_timeline.dart';

/// A synthetic clip: 21 frames at 24 fps, wings meet at frame 8, span
/// closes linearly 100 → 0 and reopens 0 → 100 (test only, not the asset).
final _t = ClapTiming(
  frameCount: 21,
  contact: 8,
  frameMs: 1000 / 24,
  span: [
    for (var i = 0; i <= 8; i++) 100 - i * 12.5,
    for (var i = 9; i <= 20; i++) (i - 8) * 100 / 12,
  ],
);

List<int> _beats(double bpm, int n, {int lead = 600, double per = 1}) => [
  for (var i = 0; i < n; i++) (lead + i * per * 60000 / bpm).round(),
];

void _expectHitsEveryOnset(ClapTimeline tl) {
  for (final o in tl.onsetsMs) {
    expect(tl.frameAt(o.toDouble()), _t.contact, reason: 'onset $o');
  }
}

void _expectInRange(ClapTimeline tl) {
  final end = (tl.endMs + 500).ceil();
  for (var ms = -500; ms <= end; ms += 3) {
    final f = tl.frameAt(ms.toDouble());
    expect(f, inInclusiveRange(0, _t.frameCount - 1), reason: 'at $ms');
  }
}

/// Wings move toward contact before every onset: the frame just before
/// the onset is a windup frame (or contact for gaps too short to move).
void _expectClosesIntoOnsets(ClapTimeline tl) {
  for (final o in tl.onsetsMs) {
    if (o == 0) continue;
    final f = tl.frameAt(o - 1.0);
    expect(f, lessThanOrEqualTo(_t.contact), reason: 'before onset $o');
  }
}

void main() {
  for (final bpm in [60.0, 120.0, 180.0]) {
    test('quarter notes at $bpm bpm clap on every beat', () {
      final tl = ClapTimeline(_t, _beats(bpm, 8));
      _expectHitsEveryOnset(tl);
      _expectInRange(tl);
      _expectClosesIntoOnsets(tl);
    });
  }

  test('slow beats: full release, rest, full windup', () {
    final tl = ClapTimeline(_t, [600, 2600]);
    expect(tl.frameAt(600 + _t.releaseMs - 1), _t.frameCount - 2);
    expect(tl.frameAt(1500), 0); // resting between claps
    expect(tl.frameAt(2600 - _t.windupMs), 0);
    expect(tl.frameAt(2599), _t.contact - 1);
  });

  test('eighths at 120 bpm open only part way', () {
    final tl = ClapTimeline(_t, _beats(120, 9, per: 0.5));
    _expectHitsEveryOnset(tl);
    _expectInRange(tl);
    _expectClosesIntoOnsets(tl);
    // 250 ms is ~6 frames: never back at full rest between claps.
    final between = [
      for (var ms = 600; ms < 600 + 250 * 8; ms += 5) tl.frameAt(ms + 0.0),
    ];
    expect(between, isNot(contains(0)));
    expect(between, isNot(contains(_t.frameCount - 1)));
  });

  test('partial opening: release end and windup start look the same', () {
    final tl = ClapTimeline(_t, [600, 850]);
    final segs = tl.segments.where((s) => s.startMs >= 600 && s.endMs <= 850);
    expect(segs, hasLength(2));
    final rel = segs.first;
    final win = segs.last;
    expect(rel.endMs, win.startMs);
    expect((_t.span[rel.to] - _t.span[win.from]).abs(), lessThan(13));
  });

  test('an irregular pattern from gaps', () {
    final tl = ClapTimeline.fromGaps(_t, [500, 250, 250, 1000, 125, 375]);
    expect(tl.onsetsMs, [334, 834, 1084, 1334, 2334, 2459, 2834]);
    _expectHitsEveryOnset(tl);
    _expectInRange(tl);
    _expectClosesIntoOnsets(tl);
  });

  test('very fast gap holds contact instead of jumping', () {
    final tl = ClapTimeline(_t, [600, 640]);
    expect(tl.frameAt(620), _t.contact);
    _expectHitsEveryOnset(tl);
  });

  test('first onset at 0 starts on the contact frame', () {
    final tl = ClapTimeline(_t, [0, 500, 1000]);
    expect(tl.frameAt(0), _t.contact);
    _expectHitsEveryOnset(tl);
    _expectInRange(tl);
  });

  test('first onset sooner than a full windup is never late', () {
    final tl = ClapTimeline(_t, [100, 1600]);
    expect(tl.frameAt(0), 0);
    expect(tl.frameAt(99), _t.contact - 1);
    expect(tl.frameAt(100), _t.contact);
  });

  test('single onset and the rest pose after it', () {
    final tl = ClapTimeline(_t, [1000]);
    expect(tl.frameAt(0), 0);
    expect(tl.frameAt(1000), _t.contact);
    expect(tl.frameAt(1000 + _t.releaseMs + 1), 0);
    expect(tl.endMs, 1000 + _t.releaseMs);
  });

  test('no onsets: rest only', () {
    final tl = ClapTimeline(_t, const []);
    expect(tl.frameAt(0), 0);
    expect(tl.frameAt(5000), 0);
    expect(tl.endMs, 0);
  });

  test('rejects unordered, negative onsets and non-positive gaps', () {
    expect(() => ClapTimeline(_t, [500, 500]), throwsArgumentError);
    expect(() => ClapTimeline(_t, [500, 400]), throwsArgumentError);
    expect(() => ClapTimeline(_t, [-10, 400]), throwsArgumentError);
    expect(() => onsetsFromGaps([500, 0], leadInMs: 0), throwsArgumentError);
  });
}
