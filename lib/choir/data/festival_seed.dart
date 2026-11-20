import '../domain/festival.dart';

/// The guide's starting entries (STRAT-03 Faz 6), from web research on 14
/// November 2026. Every entry is [FestivalCheck.webSearch]: found in search
/// results quoting the organiser's page, not yet read there by a person.
/// The screen says so; before relying on a date, open the official page.
/// The server's `festivals` table replaces these entry by entry.
final _checked = DateTime.utc(2026, 11, 14);

DateTime _d(int y, int m, int d) => DateTime.utc(y, m, d);

List<Festival> bundledFestivals() => [
  Festival(
    id: 'wcg-linz-2027',
    name: 'World Choir Games 2027',
    city: 'Linz',
    countryCode: 'AT',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl:
        'https://www.interkultur.com/events/world-choir-games/linz-2027',
    startsOn: _d(2027, 7, 21),
    endsOn: _d(2027, 7, 31),
    applyBy: _d(2027, 1, 20),
    summaryTr: 'Interkultur\'un dünya koro oyunları; yarışma ve festival.',
    summaryEn: 'Interkultur\'s world choir games; competition and festival.',
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'brahms-wernigerode-2027',
    name: 'International Johannes Brahms Choir Festival and Competition',
    city: 'Wernigerode',
    countryCode: 'DE',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl: 'https://www.interkultur.com/events/2027/wernigerode',
    startsOn: _d(2027, 5, 19),
    endsOn: _d(2027, 5, 23),
    earlyApplyBy: _d(2026, 10, 19),
    applyBy: _d(2026, 12, 14),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'soundwaves-burgas-2027',
    name: 'SOUND WAVES Burgas',
    city: 'Burgas',
    countryCode: 'BG',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl: 'https://www.interkultur.com/events/2027/burgas',
    earlyApplyBy: _d(2026, 10, 26),
    applyBy: _d(2026, 12, 9),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'hull-2027',
    name: 'Hull International Choir Competition',
    city: 'Hull',
    countryCode: 'GB',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl: 'https://www.interkultur.com/events/2027/hull',
    earlyApplyBy: _d(2026, 9, 28),
    applyBy: _d(2026, 12, 7),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'isola-del-sole-2027',
    name: 'Isola del Sole',
    city: 'Grado',
    countryCode: 'IT',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl: 'https://www.interkultur.com/events/2027/grado',
    earlyApplyBy: _d(2027, 2, 22),
    applyBy: _d(2027, 5, 10),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'sing-for-gold-riga-2027',
    name: 'SING FOR GOLD – The World Choral Cup',
    city: 'Riga',
    countryCode: 'LV',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl: 'https://www.interkultur.com/events/2027/riga',
    earlyApplyBy: _d(2027, 3, 8),
    applyBy: _d(2027, 5, 18),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'canta-al-mar-2027',
    name: 'Canta al mar',
    city: 'Calella',
    countryCode: 'ES',
    region: FestivalRegion.europe,
    kind: FestivalKind.festival,
    officialUrl: 'https://www.interkultur.com/events/2027/calella',
    earlyApplyBy: _d(2027, 3, 15),
    applyBy: _d(2027, 5, 24),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'marktoberdorf-2027',
    name: 'International Chamber Choir Competition Marktoberdorf',
    city: 'Marktoberdorf',
    countryCode: 'DE',
    region: FestivalRegion.europe,
    kind: FestivalKind.competition,
    officialUrl:
        'https://www.kammerchorwettbewerb.org/en/call-for-entries.html',
    startsOn: _d(2027, 5, 14),
    endsOn: _d(2027, 5, 18),
    applyBy: _d(2026, 10, 31),
    summaryTr: 'Oda koroları için; başvuru kapandı.',
    summaryEn: 'For chamber choirs; applications have closed.',
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'tallinn-2027',
    name: 'International Choir Festival "Tallinn 2027"',
    city: 'Tallinn',
    countryCode: 'EE',
    region: FestivalRegion.europe,
    kind: FestivalKind.festival,
    officialUrl:
        'https://kooriyhing.ee/en/event/the-19th-international-choir-festival-tallinn-2027/',
    startsOn: _d(2027, 4, 22),
    endsOn: _d(2027, 4, 25),
    applyBy: _d(2026, 11, 1),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'hoian-2027',
    name: 'Vietnam International Choir Competition',
    city: 'Hội An',
    countryCode: 'VN',
    region: FestivalRegion.asia,
    kind: FestivalKind.competition,
    officialUrl: 'https://www.interkultur.com/events/2027/hoian',
    applyBy: _d(2026, 11, 30),
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'tks',
    name: 'Türkiye Korolar Şenliği',
    city: 'Ankara',
    countryCode: 'TR',
    region: FestivalRegion.turkey,
    kind: FestivalKind.festival,
    officialUrl: 'https://turkiyekorolarsenligi.org/basvuru.html',
    summaryTr:
        'Türkiye Polifonik Korolar Derneği düzenler. Çoksesli koro yazılı '
        'başvurur; sahne 10–20 dakika. Korolar birbiriyle yarışmaz. '
        'Sonraki dönemin tarihi henüz yayımlanmadı.',
    summaryEn:
        'Run by the Turkish Polyphonic Choirs Association. Polyphonic choirs '
        'apply in writing; 10–20 minutes on stage. Choirs do not compete '
        'with each other. Next dates not announced yet.',
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'ibb-istanbul',
    name: 'İstanbul Uluslararası Koro Festivali',
    city: 'İstanbul',
    countryCode: 'TR',
    region: FestivalRegion.turkey,
    kind: FestivalKind.festival,
    officialUrl:
        'https://orkestralar.ibb.istanbul/4-uluslararasi-istanbul-koro-festivali-4th-international-istanbul-choir-festival/',
    summaryTr:
        'İBB düzenler. Bir şef yalnız bir koroyla başvurur; kontenjan ve '
        'jüri seçimi var. Yeni dönem tarihi doğrulanmadı.',
    summaryEn:
        'Run by Istanbul Metropolitan Municipality. One conductor applies '
        'with one choir; places are limited and chosen by a jury. Next '
        'dates not confirmed.',
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
  Festival(
    id: 'akdeniz-antalya',
    name: 'Akdeniz Üniversitesi Koro Festivali',
    city: 'Antalya',
    countryCode: 'TR',
    region: FestivalRegion.turkey,
    kind: FestivalKind.festival,
    officialUrl: 'https://www.akdenizkorofest.org/festivalsartlar',
    applyBy: _d(2026, 9, 30),
    summaryTr: 'Katılım ücretsiz; en fazla 20 koro. 2026 başvurusu kapandı.',
    summaryEn: 'Free to take part; up to 20 choirs. 2026 call has closed.',
    checkedOn: _checked,
    check: FestivalCheck.webSearch,
  ),
];
