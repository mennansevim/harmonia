import 'dart:math' as math;

import '../../domain/lang.dart';
import '../domain/music.dart';

/// One short echo melody as semitone steps from its first-degree tonic.
class EchoMelody {
  const EchoMelody(this.id, this.steps, this._name, this._nameEn);
  final String id;
  final List<int> steps;
  final String _name, _nameEn;
  String get name => tr(_name, _nameEn);
  int get lowest => steps.reduce(math.min);
  int get highest => steps.reduce(math.max);
}

class EchoLevel {
  const EchoLevel(this._title, this._titleEn, this.melodies);
  final String _title, _titleEn;
  final List<EchoMelody> melodies;
  String get title => tr(_title, _titleEn);
}

/// Easy to hard: note count first, then leap size and colour. Every melody
/// keeps the 3–8 note limit of the diagnostic reference and spans at most an
/// octave so it fits any measured practice range.
const echoLevels = <EchoLevel>[
  EchoLevel('Üç ses, adım adım', 'Three notes, step by step', [
    EchoMelody('l1-up', [0, 2, 4], 'Çıkış', 'Rising'),
    EchoMelody('l1-down', [4, 2, 0], 'İniş', 'Falling'),
    EchoMelody('l1-turn', [0, 2, 0], 'Komşu ses', 'Neighbour note'),
    EchoMelody('l1-upper', [4, 5, 4], 'Üst komşu', 'Upper neighbour'),
    EchoMelody('l1-valley', [2, 0, 2], 'Vadi', 'Valley'),
  ]),
  EchoLevel('Üç ses, küçük atlama', 'Three notes, small leaps', [
    EchoMelody('l2-arp-up', [0, 4, 7], 'Çıkan arpej', 'Rising arpeggio'),
    EchoMelody('l2-arp-down', [7, 4, 0], 'İnen arpej', 'Falling arpeggio'),
    EchoMelody('l2-fourth', [0, 5, 4], 'Dörtlü ve dönüş', 'Fourth and back'),
    EchoMelody('l2-minor', [0, 3, 5], 'Minör renk', 'Minor colour'),
    EchoMelody('l2-fall', [7, 5, 0], 'Yukarıdan düşüş', 'Drop from above'),
  ]),
  EchoLevel('Dört ses, adım adım', 'Four notes, step by step', [
    EchoMelody('l3-climb', [0, 2, 4, 5], 'Merdiven', 'Staircase'),
    EchoMelody(
      'l3-descent',
      [5, 4, 2, 0],
      'Merdivenden iniş',
      'Down the stairs',
    ),
    EchoMelody('l3-wave', [0, 2, 4, 2], 'Dalga', 'Wave'),
    EchoMelody('l3-leading', [0, -1, 0, 2], 'Yeden ses', 'Leading tone'),
    EchoMelody('l3-minor', [2, 3, 5, 3], 'Minör dalga', 'Minor wave'),
  ]),
  EchoLevel('Dört ses, atlamalı', 'Four notes with leaps', [
    EchoMelody('l4-arch', [0, 4, 7, 4], 'Kemer', 'Arch'),
    EchoMelody('l4-fifth', [0, 7, 5, 4], 'Beşli ve iniş', 'Fifth and down'),
    EchoMelody('l4-skip', [7, 0, 4, 2], 'Uzak atlama', 'Wide skip'),
    EchoMelody('l4-minor', [0, 3, 7, 5], 'Minör arpej', 'Minor arpeggio'),
    EchoMelody('l4-sixth', [0, 5, 9, 7], 'Altılı', 'Sixth'),
  ]),
  EchoLevel('Beş ses, akan ezgi', 'Five notes, flowing', [
    EchoMelody('l5-scale', [0, 2, 4, 5, 7], 'Beşli dizi', 'Five-note scale'),
    EchoMelody('l5-back', [7, 5, 4, 2, 0], 'Diziden iniş', 'Scale down'),
    EchoMelody('l5-hill', [0, 2, 4, 2, 0], 'Tepe', 'Hill'),
    EchoMelody('l5-zigzag', [0, 4, 2, 5, 4], 'Zikzak', 'Zigzag'),
    EchoMelody('l5-minor', [0, 2, 3, 5, 7], 'Minör dizi', 'Minor scale'),
  ]),
  EchoLevel('Beş ses, geniş ve renkli', 'Five notes, wide and colourful', [
    EchoMelody('l6-leaps', [0, 7, 5, 9, 7], 'Geniş atlamalar', 'Wide leaps'),
    EchoMelody('l6-aug', [0, 1, 4, 5, 4], 'Artık ikili', 'Augmented second'),
    EchoMelody('l6-octave', [0, 4, 7, 12, 7], 'Oktav tepesi', 'Octave peak'),
    EchoMelody(
      'l6-fall',
      [12, 7, 4, 5, 0],
      'Oktavdan iniş',
      'Down from the octave',
    ),
    EchoMelody('l6-seventh', [0, 3, 7, 10, 7], 'Minör yedili', 'Minor seventh'),
  ]),
  EchoLevel('Beş ses, kromatik', 'Five notes, chromatic', [
    EchoMelody('l7-neighbour', [0, 1, 2, 1, 0], 'Yarım adımlar', 'Half steps'),
    EchoMelody('l7-slide', [4, 3, 2, 1, 0], 'Kromatik iniş', 'Chromatic fall'),
    EchoMelody(
      'l7-zigzag',
      [0, 2, 1, 3, 2],
      'Kromatik zikzak',
      'Chromatic zigzag',
    ),
    EchoMelody('l7-lean', [7, 6, 7, 4, 3], 'Yaslanan ses', 'Leaning note'),
    EchoMelody('l7-return', [0, 4, 3, 2, 0], 'Atla ve süzül', 'Leap and slide'),
  ]),
  EchoLevel('Beş ses, makam rengi', 'Five notes, modal colour', [
    EchoMelody('l8-hicaz', [0, 1, 4, 5, 7], 'Hicaz çıkış', 'Hijaz rising'),
    EchoMelody('l8-hicaz-down', [7, 5, 4, 1, 0], 'Hicaz iniş', 'Hijaz falling'),
    EchoMelody('l8-kurdi', [0, 1, 3, 5, 3], 'Kürdi rengi', 'Kurdi colour'),
    EchoMelody('l8-nikriz', [0, 2, 3, 6, 7], 'Nikriz rengi', 'Nikriz colour'),
    EchoMelody('l8-dorian', [0, 3, 5, 9, 7], 'Dor rengi', 'Dorian colour'),
  ]),
  EchoLevel('Beş ses, uzak atlamalar', 'Five notes, far leaps', [
    EchoMelody(
      'l9-fifths',
      [0, 7, 2, 9, 4],
      'Beşli zinciri',
      'Chain of fifths',
    ),
    EchoMelody('l9-sixth', [0, 8, 7, 3, 0], 'Küçük altılı', 'Minor sixth'),
    EchoMelody('l9-octave', [12, 0, 7, 4, 9], 'Oktav düşüşü', 'Octave drop'),
    EchoMelody('l9-seventh', [0, 10, 7, 3, 5], 'Yedili atlama', 'Seventh leap'),
    EchoMelody(
      'l9-peak',
      [0, 9, 7, 12, 4],
      'Tepeye sıçrama',
      'Jump to the top',
    ),
  ]),
  EchoLevel('Beş ses, yön değiştiren', 'Five notes, changing direction', [
    EchoMelody('l10-swing', [0, 5, -2, 7, 3], 'Salınım', 'Swing'),
    EchoMelody('l10-tritone', [0, 6, 5, 11, 7], 'Triton', 'Tritone'),
    EchoMelody(
      'l10-cross',
      [4, -1, 7, 2, 9],
      'Çapraz adımlar',
      'Crossing steps',
    ),
    EchoMelody('l10-wide', [0, 11, 7, 1, 4], 'Geniş zikzak', 'Wide zigzag'),
    EchoMelody('l10-fall', [7, 1, 4, 10, 5], 'Düş ve tırman', 'Fall and climb'),
  ]),
  EchoLevel('Altı ses, adım adım', 'Six notes, step by step', [
    EchoMelody(
      'l11-scale',
      [0, 2, 4, 5, 7, 9],
      'Altılı dizi',
      'Six-note scale',
    ),
    EchoMelody(
      'l11-back',
      [9, 7, 5, 4, 2, 0],
      'Altılıdan iniş',
      'Six notes down',
    ),
    EchoMelody('l11-wave', [0, 2, 4, 5, 4, 2], 'Uzun dalga', 'Long wave'),
    EchoMelody('l11-minor', [0, 2, 3, 5, 7, 8], 'Minör altılı', 'Minor six'),
    EchoMelody(
      'l11-valley',
      [4, 2, 0, 2, 4, 5],
      'Vadiden çıkış',
      'Out of the valley',
    ),
  ]),
  EchoLevel('Altı ses, atlamalı', 'Six notes with leaps', [
    EchoMelody(
      'l12-arp',
      [0, 4, 7, 5, 4, 2],
      'Arpej ve iniş',
      'Arpeggio and down',
    ),
    EchoMelody(
      'l12-fifth',
      [0, 7, 5, 4, 2, 0],
      'Beşliden eve',
      'Home from the fifth',
    ),
    EchoMelody(
      'l12-thirds',
      [0, 4, 2, 5, 4, 7],
      'Üçlü zinciri',
      'Chain of thirds',
    ),
    EchoMelody('l12-minor', [0, 3, 7, 5, 3, 0], 'Minör kemer', 'Minor arch'),
    EchoMelody('l12-bowl', [7, 4, 0, 2, 4, 7], 'Çanak', 'Bowl'),
  ]),
  EchoLevel('Yedi ses, akan ezgi', 'Seven notes, flowing', [
    EchoMelody(
      'l13-scale',
      [0, 2, 4, 5, 7, 9, 11],
      'Yedi sesli dizi',
      'Seven-note scale',
    ),
    EchoMelody('l13-turn', [0, 2, 4, 5, 7, 5, 4], 'Çık ve dön', 'Up and turn'),
    EchoMelody('l13-dip', [7, 5, 4, 2, 0, 2, 4], 'İn ve dön', 'Down and turn'),
    EchoMelody(
      'l13-minor',
      [0, 2, 3, 5, 7, 8, 7],
      'Minör cümle',
      'Minor phrase',
    ),
    EchoMelody('l13-arch', [0, 4, 7, 9, 7, 4, 0], 'Büyük kemer', 'Great arch'),
  ]),
  EchoLevel('Sekiz ses, tam cümle', 'Eight notes, a full phrase', [
    EchoMelody(
      'l14-major',
      [0, 2, 4, 5, 7, 9, 11, 12],
      'Majör gam',
      'Major scale',
    ),
    EchoMelody(
      'l14-down',
      [12, 11, 9, 7, 5, 4, 2, 0],
      'Gamdan iniş',
      'Scale down',
    ),
    EchoMelody(
      'l14-minor',
      [0, 2, 3, 5, 7, 8, 10, 12],
      'Minör gam',
      'Minor scale',
    ),
    EchoMelody(
      'l14-peak',
      [0, 4, 7, 12, 7, 4, 2, 0],
      'Zirve ve dönüş',
      'Peak and back',
    ),
    EchoMelody(
      'l14-song',
      [0, 2, 4, 2, 5, 4, 2, 0],
      'Şarkı cümlesi',
      'Song phrase',
    ),
  ]),
];

/// The sung notes of [melody] placed inside [low]..[high] (MIDI), with the
/// tonic nudged by [shift] semitones when the range allows it, so a repeated
/// shape comes back in another key. Kept within 82–1047 Hz (E2–C6).
List<int> placeMelody(EchoMelody melody, int low, int high, {int shift = 0}) {
  final lo = math.max(40, low + 2), hi = math.min(84, high - 2);
  final minTonic = lo - melody.lowest, maxTonic = hi - melody.highest;
  final centre = ((lo + hi) / 2 - (melody.lowest + melody.highest) / 2).round();
  final tonic = minTonic > maxTonic
      ? centre
      : (centre + shift).clamp(minTonic, maxTonic);
  return [for (final s in melody.steps) tonic + s];
}

/// The learner's practice range: the measured range test if any, else the
/// chosen choir part, else a neutral middle range.
(int, int) echoRange(String? koroRange, VoicePart? part) {
  if (measuredRange(koroRange) case final measured?) return measured;
  if (part != null) return (part.low, part.high);
  return (53, 69);
}

/// A melody of [level], never the same id twice in a row.
EchoMelody pickEchoMelody(math.Random random, int level, {String? after}) {
  final pool = echoLevels[level.clamp(0, echoLevels.length - 1)].melodies
      .where((m) => m.id != after)
      .toList();
  return pool[random.nextInt(pool.length)];
}

/// The programme's singing line (2026-12-09 revision): one short melody
/// per level, sung back in the learner's range as an unscored lesson step.
/// Degrees from the tonic; each keeps the echo limits (3–8 notes, at most
/// an octave). Developer drafts, not educator-approved.
const singLineMelodies = <EchoMelody>[
  EchoMelody('sing-s2-rise', [0, 2, 4], 'Üç notalık çıkış', 'Three-note rise'),
  EchoMelody(
    'sing-s3-steps',
    [0, 2, 0, 1, 0],
    'Tam ses, yarım ses',
    'Whole step, half step',
  ),
  EchoMelody('sing-s4-triad', [0, 4, 7, 4, 0], 'Tonik üçlüsü', 'Tonic triad'),
  EchoMelody(
    'sing-s5-fifth',
    [0, 7, 0, 5, 0],
    'Beşli ve dörtlü',
    'Fifth and fourth',
  ),
  EchoMelody('sing-s6-degrees', [0, 7, 4, 0], '1, 5, 3, 1', '1, 5, 3, 1'),
  EchoMelody(
    'sing-s7-scale',
    [0, 2, 4, 5, 7, 9, 7],
    "1'den 6'ya",
    'From 1 to 6',
  ),
  EchoMelody(
    'sing-s8-leading',
    [12, 11, 12, 7, 0],
    'Yeden ses',
    'Leading note',
  ),
  EchoMelody('sing-s9-minor', [0, 2, 3, 5, 7], 'Minör beşli', 'Minor five'),
  EchoMelody(
    'sing-s10-down',
    [12, 7, 4, 0],
    'Oktavdan iniş',
    'Down from the octave',
  ),
  EchoMelody('sing-s11-penta', [0, 2, 4, 7, 9], 'Pentatonik', 'Pentatonic'),
];

/// An echo melody by id, with the echo level its length belongs to: the
/// ladder's own melodies first, then the singing line's (placed on the
/// first ladder level with as many notes). Null for an unknown id.
(int, EchoMelody)? echoMelodyById(String id) {
  for (final (i, level) in echoLevels.indexed) {
    for (final m in level.melodies) {
      if (m.id == id) return (i, m);
    }
  }
  for (final m in singLineMelodies) {
    if (m.id != id) continue;
    final i = echoLevels.indexWhere(
      (l) => l.melodies.first.steps.length >= m.steps.length,
    );
    return (i < 0 ? echoLevels.length - 1 : i, m);
  }
  return null;
}
