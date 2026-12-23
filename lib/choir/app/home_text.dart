import '../../domain/lang.dart';
import '../domain/event.dart';
import 'choir_text.dart';

/// Words of the choir's front door and home page (KORO-GIRIS-01).
extension HomeText on CT {
  String _(String tr, String english) =>
      en ? translateEnglish(english, language) : tr;

  // Before a choir
  String get entryTitle => _('Koroda yerini al', 'Take your place');
  String get entryBody => _(
    'Şefinin verdiği davet koduyla katıl. Şef onaylayınca partin belirlenir.',
    'Join with the invite code from your conductor. Once they approve, your part is set.',
  );
  String get entryFileBody => _(
    'Şefinin gönderdiği davet dosyasını aç ve partini seç.',
    'Open the invite file from your conductor and choose your part.',
  );
  String get entryConductor =>
      _('Koronun şefi misin?', 'Do you conduct the choir?');
  String get entrySignInFirst =>
      _('İkisi için de önce giriş yapılır.', 'Both start with signing in.');
  String waitingBody(String choir) => choir.isEmpty
      ? _(
          'Şef isteğini onaylayınca koro burada açılır.',
          'The choir opens here once the conductor approves your request.',
        )
      : _(
          '$choir: şef isteğini onaylayınca koro burada açılır.',
          '$choir: the choir opens here once the conductor approves your request.',
        );
  String get waitingCheck => _('Durumu yenile', 'Check again');
  String get account => _('Hesap', 'Account');
  String get signedInNoEmail => _('Giriş yapıldı', 'Signed in');

  // Choir home
  String get switchChoir => _('Koro değiştir', 'Switch choir');
  String conductorLine(int singers) => singers == 0
      ? conductorTag
      : _(
          'Şef · $singers korist',
          'Conductor · ${singers == 1 ? '1 singer' : '$singers singers'}',
        );
  String get allSent => _('Hepsi gönderildi', 'All sent');
  String morePieces(int n) =>
      _('$n eser daha', n == 1 ? '1 more piece' : '$n more pieces');
  String get seeWork => _('Ödeve bak', 'See assignment');
  String get startListening => _('Dinlemeye başla', 'Start listening');
  String takesIn(int sent, int total) =>
      _('$sent / $total kayıt geldi', '$sent of $total takes in');
  String get noWorkOnline => _(
    'Şimdilik ödev yok. Şef ekleyince burada görünür.',
    'No assignment for now. It shows here once your conductor adds one.',
  );
  String get noPartYet => _(
    'Partin henüz belirlenmedi. Şef belirleyince ödevlerin burada görünür.',
    'Your part is not set yet. Your assignments show here once your conductor sets it.',
  );
  String get noPartShort =>
      _('Partin henüz belirlenmedi', 'Your part is not set yet');
  String turnout(RsvpAnswer? a, int n) => switch (a) {
    RsvpAnswer.coming => _('$n geliyor', '$n coming'),
    RsvpAnswer.maybe => _('$n belki', '$n maybe'),
    RsvpAnswer.notComing => _('$n gelemiyor', '$n not coming'),
    null => _('$n yanıt yok', '$n no answer'),
  };
  String get addEvent => _('Prova ya da konser ekle', 'Add a rehearsal');
  String get addEventSub => _(
    'Koristler tarihi görür, geleceğini yazar',
    'Singers see the date and answer',
  );
  String get inviteSingers => _('Koristlerini davet et', 'Invite your singers');
  String get inviteSingersBody => _(
    'Koro hazır, yerler henüz boş.',
    'The choir is ready; its places are still empty.',
  );

  String openingChoir(String name) => _('$name açılıyor…', 'Opening $name…');

  /// "Yarın 19:30" when it is close, "14 Kas Cum 19:30" otherwise.
  String eventHeadline(DateTime now, ChoirEvent e, String day, String time) {
    final local = e.startsAt.toLocal();
    final hours = DateTime(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime(now.year, now.month, now.day)).inHours;
    // Today or tomorrow; 25 hours covers the day the clocks go back.
    return hours <= 25 ? '${eventIn(now, e.startsAt)} $time' : '$day $time';
  }
}
