import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../lang.dart';

/// One written note of a [FamousTune]: [midi], when it starts and how long
/// it lasts, both in quarter-note beats from the beginning.
class TuneNote {
  const TuneNote(this.midi, this.startBeat, this.beats);
  final int midi;
  final double startBeat, beats;
}

/// The opening of a well-known melody, for "Yanlış notayı bul" (OYUN-HATA-01).
///
/// Only the bare melody is stored, typed by hand from a public score of a
/// work that is out of copyright; no recording, arrangement or lyric is
/// copied. [source] names the score and the page revision it was read from.
class FamousTune {
  const FamousTune({
    required this.id,
    required this.titleTr,
    required this.titleEn,
    required this.origin,
    required this.source,
    required this.score,
    required this.bpm,
    required this.tonic,
    this.minor = false,
    this.familiar = false,
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });

  final String id;
  final String titleTr, titleEn;

  /// Composer with dates, or "traditional" — why the melody is free to use.
  final String origin;
  final String source;

  /// `NAME[OCTAVE][:BEATS]` tokens; `r` is a rest, one beat is a quarter.
  final String score;

  /// Quarter notes per minute.
  final int bpm;

  /// Pitch class of the key (0 = C).
  final int tonic;
  final bool minor;

  /// Taught at school or heard everywhere in Turkey: the first level uses
  /// only these. A developer estimate, to be checked with real learners.
  final bool familiar;
  final ContentReviewStatus review;

  String get title => tr(titleTr, titleEn);

  List<TuneNote> get notes => parseTune(score);

  /// Pitch classes that belong to the key; minor also takes the raised
  /// sixth and seventh, which its melodies use.
  Set<int> get scale => {
    for (final step
        in minor
            ? const [0, 2, 3, 5, 7, 8, 9, 10, 11]
            : const [0, 2, 4, 5, 7, 9, 11])
      (tonic + step) % 12,
  };

  /// True when the melody itself leaves its key; an "in the key" error
  /// cannot be judged fairly there.
  bool get chromatic => notes.any((n) => !scale.contains(n.midi % 12));
}

const _names = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11};
final _token = RegExp(r'^(?:r|([A-G])([#b]?)(\d))(?::([\d.]+))?$');

/// Reads a [FamousTune.score]. Throws [FormatException] on a typing mistake,
/// so a broken tune fails its test instead of sounding wrong by accident.
List<TuneNote> parseTune(String score) {
  final notes = <TuneNote>[];
  var beat = 0.0;
  for (final word in score.trim().split(RegExp(r'\s+'))) {
    final m = _token.firstMatch(word);
    if (m == null) throw FormatException('Bad tune token', word);
    final beats = double.parse(m[4] ?? '1');
    if (beats <= 0) throw FormatException('Bad length', word);
    if (m[1] != null) {
      final shift = switch (m[2]) {
        '#' => 1,
        'b' => -1,
        _ => 0,
      };
      notes.add(
        TuneNote(
          12 * (int.parse(m[3]!) + 1) + _names[m[1]]! + shift,
          beat,
          beats,
        ),
      );
    }
    beat += beats;
  }
  return notes;
}

const _trad = 'traditional';

/// The catalogue. Draft content: the melodies were checked against the named
/// score by the developer, a musician has not listened to them yet.
const List<FamousTune> famousTunes = [
  FamousTune(
    id: 'ode-to-joy',
    titleTr: 'Neşeye Övgü',
    titleEn: 'Ode to Joy',
    origin: 'Beethoven (1770–1827)',
    source: 'en.wikipedia Ode to Joy, rev 1389599486',
    score: 'B4 B4 C5 D5 D5 C5 B4 A4 G4 G4 A4 B4 B4:1.5 A4:0.5 A4:2',
    bpm: 126,
    tonic: 7,
    familiar: true,
  ),
  FamousTune(
    id: 'twinkle',
    titleTr: 'Daha Dün Annemizin',
    titleEn: 'Twinkle, Twinkle, Little Star',
    origin: _trad,
    source: 'en.wikipedia Twinkle, Twinkle, Little Star, rev 1392440379',
    score: 'C4 C4 G4 G4 A4 A4 G4:2 F4 F4 E4 E4 D4 D4 C4:2',
    bpm: 116,
    tonic: 0,
    familiar: true,
  ),
  FamousTune(
    id: 'frere-jacques',
    titleTr: 'Tembel Çocuk (Frère Jacques)',
    titleEn: 'Frère Jacques',
    origin: _trad,
    source: 'en.wikipedia Frère Jacques, rev 1390410102',
    score: 'F4 G4 A4 F4 F4 G4 A4 F4 A4 Bb4 C5:2 A4 Bb4 C5:2',
    bpm: 120,
    tonic: 5,
    familiar: true,
  ),
  FamousTune(
    id: 'fur-elise',
    titleTr: 'Für Elise',
    titleEn: 'Für Elise',
    origin: 'Beethoven (1770–1827)',
    source: 'en.wikipedia Für Elise, rev 1391769355',
    score: 'E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5 A4:1.5',
    bpm: 100,
    tonic: 9,
    minor: true,
    familiar: true,
  ),
  FamousTune(
    id: 'nachtmusik',
    titleTr: 'Küçük Bir Gece Müziği',
    titleEn: 'Eine kleine Nachtmusik',
    origin: 'Mozart (1756–1791)',
    source: 'en.wikipedia Eine kleine Nachtmusik, rev 1389220771',
    score: 'G4 r:0.5 D4:0.5 G4 r:0.5 D4:0.5 G4:0.5 D4:0.5 G4:0.5 B4:0.5 D5:1.5',
    bpm: 126,
    tonic: 7,
    familiar: true,
  ),
  FamousTune(
    id: 'brahms-lullaby',
    titleTr: 'Brahms Ninnisi',
    titleEn: "Brahms' Lullaby",
    origin: 'Brahms (1833–1897)',
    source: 'en.wikipedia Wiegenlied (Brahms), rev 1390760720',
    score:
        'G4:0.5 G4:0.5 Bb4:1.5 G4:0.5 G4 Bb4 r G4:0.5 Bb4:0.5 Eb5 D5:1.5 '
        'C5:0.5 C5 Bb4',
    bpm: 88,
    tonic: 3,
    familiar: true,
  ),
  FamousTune(
    id: 'silent-night',
    titleTr: 'Sessiz Gece',
    titleEn: 'Silent Night',
    origin: 'F. X. Gruber (1787–1863)',
    source: 'en.wikipedia Silent Night, rev 1392570507 (contemporary form)',
    score:
        'G4:0.75 A4:0.25 G4:0.5 E4:1.5 G4:0.75 A4:0.25 G4:0.5 E4:1.5 '
        'D5 D5:0.5 B4:1.5 C5 C5:0.5 G4:1.5',
    bpm: 72,
    tonic: 0,
    familiar: true,
  ),
  FamousTune(
    id: 'beethoven-5',
    titleTr: 'Beethoven 5. Senfoni',
    titleEn: "Beethoven's Fifth",
    origin: 'Beethoven (1770–1827)',
    source: 'en.wikipedia Symphony No. 5 (Beethoven), rev 1383986536',
    score: 'G4:0.5 G4:0.5 G4:0.5 Eb4:2 r:0.5 F4:0.5 F4:0.5 F4:0.5 D4:2',
    bpm: 112,
    tonic: 0,
    minor: true,
    familiar: true,
  ),
  FamousTune(
    id: 'vivaldi-spring',
    titleTr: 'Dört Mevsim: İlkbahar',
    titleEn: 'The Four Seasons: Spring',
    origin: 'Vivaldi (1678–1741)',
    source: 'fr.wikipedia Les Quatre Saisons, rev 237243229 (octave lower)',
    score:
        'E4:0.5 G#4:0.5 G#4:0.5 G#4:0.5 F#4:0.25 E4:0.25 B4:1.5 '
        'B4:0.25 A4:0.25 G#4:0.5 G#4:0.5 G#4:0.5 F#4:0.25 E4:0.25 B4:1.5',
    bpm: 88,
    tonic: 4,
    familiar: true,
  ),
  FamousTune(
    id: 'mountain-king',
    titleTr: 'Dağ Kralının Salonunda',
    titleEn: 'In the Hall of the Mountain King',
    origin: 'Grieg (1843–1907)',
    source: 'en.wikipedia In the Hall of the Mountain King, rev 1385156218',
    score:
        'B3:0.5 C#4:0.5 D4:0.5 E4:0.5 F#4:0.5 D4:0.5 F#4 '
        'F4:0.5 C#4:0.5 F4 E4:0.5 C4:0.5 E4',
    bpm: 116,
    tonic: 11,
    minor: true,
  ),
  FamousTune(
    id: 'happy-birthday',
    titleTr: 'İyi ki Doğdun',
    titleEn: 'Happy Birthday to You',
    origin: 'M. Hill (1859–1916), P. Hill (1868–1946)',
    source: 'en.wikipedia Happy Birthday to You, rev 1392713625',
    score: 'D4:0.75 D4:0.25 E4 D4 G4 F#4:2 D4:0.75 D4:0.25 E4 D4 A4 G4:2',
    bpm: 108,
    tonic: 7,
    familiar: true,
  ),
  FamousTune(
    id: 'turkish-march',
    titleTr: 'Türk Marşı (Mozart)',
    titleEn: 'Turkish March (Mozart)',
    origin: 'Mozart (1756–1791)',
    source: 'en.wikipedia Piano Sonata No. 11 (Mozart), rev 1388237003',
    score: 'B4:0.5 A4:0.5 G#4:0.5 A4:0.5 C5 r D5:0.5 C5:0.5 B4:0.5 C5:0.5 E5:2',
    bpm: 126,
    tonic: 9,
    minor: true,
    familiar: true,
  ),
  FamousTune(
    id: 'row-your-boat',
    titleTr: 'Row, Row, Row Your Boat',
    titleEn: 'Row, Row, Row Your Boat',
    origin: _trad,
    source: 'en.wikipedia Row, Row, Row Your Boat, rev 1390446367',
    score: 'C4:1.5 C4:1.5 C4 D4:0.5 E4:1.5 E4 D4:0.5 E4 F4:0.5 G4:3',
    bpm: 116,
    tonic: 0,
  ),
  FamousTune(
    id: 'joy-to-the-world',
    titleTr: 'Joy to the World',
    titleEn: 'Joy to the World',
    origin: 'L. Mason, 1848, after Handel (1685–1759)',
    source: 'en.wikipedia Joy to the World, rev 1391396923',
    score:
        'D5 C#5:0.75 B4:0.25 A4:1.5 G4:0.5 F#4 E4 D4:1.5 A4:0.5 B4:1.5 '
        'B4:0.5 C#5:1.5 C#5:0.5 D5:2',
    bpm: 104,
    tonic: 2,
  ),
  FamousTune(
    id: 'amazing-grace',
    titleTr: 'Amazing Grace',
    titleEn: 'Amazing Grace',
    origin: '“New Britain”, traditional, printed 1829',
    source: 'en.wikipedia Amazing Grace, rev 1392686400',
    score: 'D4 G4:2 B4:0.5 G4:0.5 B4:2 A4 G4:2 E4 D4:2',
    bpm: 92,
    tonic: 7,
  ),
  FamousTune(
    id: 'haydn-surprise',
    titleTr: 'Sürpriz Senfonisi (Haydn)',
    titleEn: 'Surprise Symphony (Haydn)',
    origin: 'Haydn (1732–1809)',
    source: 'en.wikipedia Symphony No. 94 (Haydn), rev 1389337238',
    score:
        'C4:0.5 C4:0.5 E4:0.5 E4:0.5 G4:0.5 G4:0.5 E4 '
        'F4:0.5 F4:0.5 D4:0.5 D4:0.5 B3:0.5 B3:0.5 G3',
    bpm: 76,
    tonic: 0,
  ),
  FamousTune(
    id: 'minuet-in-g',
    titleTr: 'Sol majör Menuet',
    titleEn: 'Minuet in G',
    origin: 'C. Petzold (1677–1733)',
    source: 'en.wikipedia Minuets in G major and G minor, rev 1324157674',
    score:
        'D5 G4:0.5 A4:0.5 B4:0.5 C5:0.5 D5 G4 G4 '
        'E5 C5:0.5 D5:0.5 E5:0.5 F#5:0.5 G5 G4 G4',
    bpm: 120,
    tonic: 7,
    familiar: true,
  ),
  FamousTune(
    id: 'pachelbel-canon',
    titleTr: 'Pachelbel Kanonu',
    titleEn: "Pachelbel's Canon",
    origin: 'Pachelbel (1653–1706)',
    source: "en.wikipedia Pachelbel's Canon, rev 1392180781",
    score: 'F#5 E5 D5 C#5 B4 A4 B4 C#5',
    bpm: 76,
    tonic: 2,
    familiar: true,
  ),
  FamousTune(
    id: 'mozart-40',
    titleTr: 'Mozart 40. Senfoni',
    titleEn: "Mozart's Symphony No. 40",
    origin: 'Mozart (1756–1791)',
    source:
        'en.wikipedia Symphony No. 40 (Mozart), rev 1389258098 '
        '(a fourth lower)',
    score: 'Bb4:0.5 A4:0.5 A4 Bb4:0.5 A4:0.5 A4 Bb4:0.5 A4:0.5 A4 F5:1.5',
    bpm: 120,
    tonic: 2,
    minor: true,
    familiar: true,
  ),
  FamousTune(
    id: 'alouette',
    titleTr: 'Alouette',
    titleEn: 'Alouette',
    origin: _trad,
    source: 'en.wikipedia Alouette (song), rev 1390400247',
    score: 'G4:1.5 A4:0.5 B4 B4 A4:0.5 G4:0.5 A4:0.5 B4:0.5 G4 D4',
    bpm: 116,
    tonic: 7,
  ),
  FamousTune(
    id: 'o-tannenbaum',
    titleTr: 'O Tannenbaum',
    titleEn: 'O Christmas Tree',
    origin: _trad,
    source: 'de.wikipedia O Tannenbaum, rev 272527769',
    score:
        'D4:0.5 G4:0.75 G4:0.25 G4 A4 B4:0.75 B4:0.25 B4:1.5 '
        'B4:0.5 A4:0.5 B4:0.5 C5 F#4 A4 G4',
    bpm: 96,
    tonic: 7,
  ),
  FamousTune(
    id: 'when-the-saints',
    titleTr: 'When the Saints Go Marching In',
    titleEn: 'When the Saints Go Marching In',
    origin: _trad,
    source: 'de.wikipedia When the Saints Go Marching In, rev 268342019',
    score: 'C4 E4 F4 G4:4 r C4 E4 F4 G4:4 r C4 E4 F4 G4:2 E4:2 C4:2 E4:2 D4:3',
    bpm: 184,
    tonic: 0,
    familiar: true,
  ),
  FamousTune(
    id: 'london-bridge',
    titleTr: 'London Bridge',
    titleEn: 'London Bridge Is Falling Down',
    origin: _trad,
    source: 'en.wikipedia London Bridge Is Falling Down, rev 1390388507',
    score:
        'C5:0.75 D5:0.25 C5:0.5 Bb4:0.5 A4:0.5 Bb4:0.5 C5 '
        'G4:0.5 A4:0.5 Bb4 A4:0.5 Bb4:0.5 C5',
    bpm: 96,
    tonic: 5,
    familiar: true,
  ),
  FamousTune(
    id: 'auld-lang-syne',
    titleTr: 'Auld Lang Syne',
    titleEn: 'Auld Lang Syne',
    origin: _trad,
    source: 'de.wikipedia Auld Lang Syne, rev 273249866',
    score:
        'C4 F4:1.5 F4:0.5 F4 A4 G4:1.5 F4:0.5 G4:1.5 A4:0.5 '
        'F4:0.5 F4:1.5 A4 C5 D5:3',
    bpm: 112,
    tonic: 5,
  ),
  FamousTune(
    id: 'aura-lee',
    titleTr: 'Aura Lee',
    titleEn: 'Aura Lee',
    origin: 'G. R. Poulton (1828–1867)',
    source: 'en.wikipedia Aura Lea, rev 1390423327',
    score: 'D4:1.5 G4:0.5 F#4 G4 A4 E4 A4:2 G4 F#4 E4 F#4 G4:3',
    bpm: 112,
    tonic: 7,
  ),
  FamousTune(
    id: 'baa-baa',
    titleTr: 'Baa, Baa, Black Sheep',
    titleEn: 'Baa, Baa, Black Sheep',
    origin: _trad,
    source: 'en.wikipedia Baa, Baa, Black Sheep, rev 1387046149',
    score:
        'E4 E4 B4 B4 C#5:0.5 D#5:0.5 E5:0.5 C#5:0.5 B4:2 '
        'A4 A4 G#4 G#4 F#4 F#4 E4:2',
    bpm: 112,
    tonic: 4,
  ),
  FamousTune(
    id: 'pont-davignon',
    titleTr: 'Sur le pont d’Avignon',
    titleEn: 'Sur le pont d’Avignon',
    origin: _trad,
    source: "en.wikipedia Sur le Pont d'Avignon, rev 1364376530",
    score:
        'G4:0.5 G4:0.5 G4 A4:0.5 A4:0.5 A4 B4:0.75 C5:0.25 D5:0.5 G4:0.5 '
        'F#4:0.75 G4:0.25 A4:0.5 D4:0.5',
    bpm: 96,
    tonic: 7,
  ),
  FamousTune(
    id: 'alle-meine-entchen',
    titleTr: 'Küçük Ördekler (Alle meine Entchen)',
    titleEn: 'Alle meine Entchen',
    origin: _trad,
    source: 'de.wikipedia Alle meine Entchen, rev 271445921',
    score: 'C4:0.5 D4:0.5 E4:0.5 F4:0.5 G4 G4 A4:0.5 A4:0.5 A4:0.5 A4:0.5 G4:2',
    bpm: 96,
    tonic: 0,
  ),
  FamousTune(
    id: 'hanschen-klein',
    titleTr: 'Hänschen klein',
    titleEn: 'Hänschen klein',
    origin: _trad,
    source: 'de.wikipedia Hänschen klein, rev 271769524',
    score:
        'C5:0.5 A4:0.5 A4 Bb4:0.5 G4:0.5 G4 '
        'F4:0.5 G4:0.5 A4:0.5 Bb4:0.5 C5:0.5 C5:0.5 C5',
    bpm: 96,
    tonic: 5,
  ),
  FamousTune(
    id: 'kuckuck',
    titleTr: 'Guguk Kuşu (Kuckuck, Kuckuck)',
    titleEn: 'Kuckuck, Kuckuck, ruft’s aus dem Wald',
    origin: _trad,
    source: 'de.wikipedia Kuckuck, Kuckuck, ruft’s aus dem Wald, rev 270233513',
    score: 'D5 B4 r D5 B4 r A4 G4 A4 G4:2',
    bpm: 120,
    tonic: 7,
  ),
  FamousTune(
    id: 'au-clair-de-la-lune',
    titleTr: 'Au clair de la lune',
    titleEn: 'Au clair de la lune',
    origin: _trad,
    source: 'fr.wikipedia Au clair de la lune, rev 241728770',
    score: 'C4 C4 C4 D4 E4:2 D4:2 C4 E4 D4 D4 C4:3',
    bpm: 126,
    tonic: 0,
  ),
  FamousTune(
    id: 'old-macdonald',
    titleTr: 'Ali Baba’nın Bir Çiftliği Var',
    titleEn: 'Old MacDonald Had a Farm',
    origin: _trad,
    source: 'sv.wikipedia Old MacDonald, rev 60003278',
    score: 'G4 G4 G4 D4 E4 E4 D4:2 B4 B4 A4 A4 G4:2',
    bpm: 132,
    tonic: 7,
    familiar: true,
  ),
  FamousTune(
    id: 'mary-lamb',
    titleTr: 'Mary’nin Küçük Kuzusu',
    titleEn: 'Mary Had a Little Lamb',
    origin: _trad,
    source: 'ja.wikipedia Mary Had a Little Lamb, rev 106418631',
    score: 'E4:1.5 D4:0.5 C4 D4 E4 E4 E4 r D4 D4 D4 r E4 G4 G4',
    bpm: 120,
    tonic: 0,
    familiar: true,
  ),
  FamousTune(
    id: 'swan-lake',
    titleTr: 'Kuğu Gölü',
    titleEn: 'Swan Lake',
    origin: 'Tchaikovsky (1840–1893)',
    source: 'ja.wikipedia Swan Lake, rev 108630522',
    score:
        'F#5:2 B4:0.5 C#5:0.5 D5:0.5 E5:0.5 F#5:1.5 D5:0.5 F#5:1.5 D5:0.5 '
        'F#5:1.5 B4:0.5 D5:0.5 B4:0.5 G4:0.5 D5:0.5 B4:2',
    bpm: 104,
    tonic: 11,
    minor: true,
    familiar: true,
  ),
];
