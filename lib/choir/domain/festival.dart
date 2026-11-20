/// A polyphonic choir festival or competition in the guide (STRAT-03 Faz 6).
///
/// The guide summarises and links; the official page is the authority. Each
/// entry says when and how it was last checked, and an entry not checked for
/// [staleAfter] is shown as possibly out of date. Application terms are
/// never copied, only summarised.
class Festival {
  Festival({
    required this.id,
    required this.name,
    required this.city,
    required this.countryCode,
    required this.region,
    required this.kind,
    required this.officialUrl,
    required this.checkedOn,
    required this.check,
    this.startsOn,
    this.endsOn,
    this.applyBy,
    this.earlyApplyBy,
    this.summaryTr = '',
    this.summaryEn = '',
  }) {
    if (id.trim().isEmpty || name.trim().isEmpty) {
      throw ArgumentError('Festival needs an id and a name');
    }
    if (!officialUrl.startsWith('https://')) {
      throw ArgumentError('Festival link must be https');
    }
    if (startsOn != null && endsOn != null && endsOn!.isBefore(startsOn!)) {
      throw ArgumentError('Festival ends before it starts');
    }
    if (earlyApplyBy != null &&
        applyBy != null &&
        applyBy!.isBefore(earlyApplyBy!)) {
      throw ArgumentError('Early deadline after the deadline');
    }
  }

  static const staleAfter = Duration(days: 90);

  final String id;
  final String name;
  final String city;

  /// ISO 3166-1 alpha-2.
  final String countryCode;
  final FestivalRegion region;
  final FestivalKind kind;
  final String officialUrl;

  /// Calendar dates (no time of day); null when not announced.
  final DateTime? startsOn;
  final DateTime? endsOn;
  final DateTime? applyBy;
  final DateTime? earlyApplyBy;

  /// One or two sentences in our own words; the official page decides.
  final String summaryTr;
  final String summaryEn;

  /// When the entry was last checked, and how.
  final DateTime checkedOn;
  final FestivalCheck check;

  bool isStale(DateTime now) => now.difference(checkedOn) > staleAfter;

  /// Applications are open: a known deadline that has not passed.
  bool isOpen(DateTime now) =>
      applyBy != null && !_day(now).isAfter(_day(applyBy!));

  /// Days left to apply, 0 on the last day; null when unknown or closed.
  int? daysToApply(DateTime now) =>
      isOpen(now) ? _day(applyBy!).difference(_day(now)).inDays : null;

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'countryCode': countryCode,
    'region': region.name,
    'kind': kind.name,
    'officialUrl': officialUrl,
    'startsOn': _date(startsOn),
    'endsOn': _date(endsOn),
    'applyBy': _date(applyBy),
    'earlyApplyBy': _date(earlyApplyBy),
    'summaryTr': summaryTr,
    'summaryEn': summaryEn,
    'checkedOn': _date(checkedOn),
    'check': check.name,
  };

  static String? _date(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

  factory Festival.fromJson(Map<String, Object?> j) {
    String str(String k) =>
        j[k] is String ? j[k] as String : throw FormatException(k);
    DateTime? date(String k) {
      if (j[k] == null) return null;
      final d = DateTime.parse(str(k));
      return DateTime.utc(d.year, d.month, d.day);
    }

    T named<T extends Enum>(String k, List<T> values) =>
        values.asNameMap()[j[k]] ?? (throw FormatException(k));
    return Festival(
      id: str('id'),
      name: str('name'),
      city: str('city'),
      countryCode: str('countryCode'),
      region: named('region', FestivalRegion.values),
      kind: named('kind', FestivalKind.values),
      officialUrl: str('officialUrl'),
      startsOn: date('startsOn'),
      endsOn: date('endsOn'),
      applyBy: date('applyBy'),
      earlyApplyBy: date('earlyApplyBy'),
      summaryTr: j['summaryTr'] as String? ?? '',
      summaryEn: j['summaryEn'] as String? ?? '',
      checkedOn: date('checkedOn')!,
      check: named('check', FestivalCheck.values),
    );
  }
}

enum FestivalRegion { turkey, europe, northAmerica, asia, other }

enum FestivalKind { festival, competition }

/// How an entry was last checked.
enum FestivalCheck {
  /// Read on the organiser's own page by a person.
  official,

  /// Found through web search results that quote the organiser's page; not
  /// yet read on the page itself. Shown as such.
  webSearch,
}

/// Open calls first, soonest deadline first; then the rest by start date;
/// unknown dates last. Optionally one [region].
List<Festival> festivalGuide(
  List<Festival> all,
  DateTime now, {
  FestivalRegion? region,
}) {
  final list = [
    for (final f in all)
      if (region == null || f.region == region) f,
  ];
  int byDate(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b ? 0 : (a == null ? 1 : -1);
    return a.compareTo(b);
  }

  list.sort((a, b) {
    final ao = a.isOpen(now), bo = b.isOpen(now);
    if (ao != bo) return ao ? -1 : 1;
    final c = ao
        ? byDate(a.applyBy, b.applyBy)
        : byDate(a.startsOn, b.startsOn);
    return c != 0 ? c : a.name.compareTo(b.name);
  });
  return list;
}

/// Merges the server's entries over the bundled ones (same id: server
/// wins), so the guide works offline and improves when online.
List<Festival> mergeFestivals(List<Festival> bundled, List<Festival> server) =>
    [
      ...server,
      for (final f in bundled)
        if (!server.any((s) => s.id == f.id)) f,
    ];
