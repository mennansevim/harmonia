import 'package:flutter/widgets.dart';

import '../../domain/lang.dart';

import '../data/choir_bundle.dart';
import '../online/choir_backend.dart';
import '../domain/assignment.dart';
import '../domain/assignment_edit.dart';
import '../domain/choir.dart';
import '../domain/event.dart';
import '../domain/festival.dart';
import '../domain/part_ladder.dart';
import '../domain/guided_blocks.dart';
import '../domain/range_result.dart';
import '../domain/resource.dart';
import '../domain/submission.dart';
import '../domain/year_program.dart';

/// Choir module wording. Turkish on Turkish devices, English everywhere else,
/// so a choir abroad can use the module today; the rest of the app is still
/// Turkish. New languages are added here.
class CT {
  const CT(this.en, [this.language = 'en']);
  final bool en;

  /// The catalog language when [en] is true (STRAT-03 Faz 2.1): English
  /// source texts are looked up in it, falling back to English.
  final String language;

  static CT of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return CT(code != 'tr', code);
  }

  String _(String tr, String english) =>
      en ? translateEnglish(english, language) : tr;

  /// Section labels in capitals. Dart's toUpperCase ignores Turkish, where
  /// i capitalises to İ and ı to I.
  String caps(String label) => en
      ? label.toUpperCase()
      : label.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

  // Hub
  String get tabLabel => _('Koro', 'Choir');
  String get hubSubtitle => _(
    'Ödevler, eşlikli kayıt, şefin geri bildirimi',
    'Assignments, accompanied takes, your conductor\'s feedback',
  );
  String get introTitle => _('Koronun tek yeri', 'One place for your choir');
  String get introBody => _(
    'Şef ödevi verir, MIDI ile çalışırsın, tek telefonla eşlikli kaydedersin, şef dinleyip geri döner.',
    'The conductor sets the work, you practise with the MIDI, record with accompaniment on one phone, and the conductor replies.',
  );
  String get createChoir => _('Koro oluştur', 'Create a choir');
  String get openPackage => _('Koro paketini aç', 'Open a choir package');
  String get openFile => _('Gelen dosyayı aç', 'Open a received file');
  String get howSharing => _(
    'Sunucu yok: dosyalar bu cihazda kalır. Paylaşımı sen yaparsın; koronun kullandığı her kanal olur.',
    'No server: files stay on this device. You do the sharing, over whatever your choir already uses.',
  );
  String get choirName => _('Koronun adı', 'Choir name');
  String get yourName => _('Adın', 'Your name');
  String get conductorRole => _('Şef', 'Conductor');
  String get create => _('Oluştur', 'Create');
  String get joinTitle => _('Koroya katıl', 'Join the choir');
  String get whichPart => _('Partin hangisi?', 'Which part do you sing?');
  String get join => _('Katıl', 'Join');
  String get loadErrorBody => _(
    'Koro verileri okunamadı. Veriyi korumak için değişiklik kaydedilmiyor.',
    'Choir data could not be read. To protect it, nothing is being saved.',
  );

  String partName(ChoirPart p) => switch (p) {
    ChoirPart.soprano => 'Soprano',
    ChoirPart.alto => 'Alto',
    ChoirPart.tenor => 'Tenor',
    ChoirPart.bass => _('Bas', 'Bass'),
  };

  String bundleProblem(BundleProblem p) => switch (p) {
    BundleProblem.notABundle => _(
      'Bu bir Vocalart koro dosyası değil.',
      'This is not a Vocalart choir file.',
    ),
    BundleProblem.tooLarge => _('Dosya çok büyük.', 'This file is too large.'),
    BundleProblem.damaged => _(
      'Dosya bozuk ya da eksik.',
      'This file is damaged or incomplete.',
    ),
    BundleProblem.newerVersion => _(
      'Bu dosya için uygulamayı güncelle.',
      'Update the app to open this file.',
    ),
    BundleProblem.ownChoir => _(
      'Bu paketi sen hazırladın.',
      'You made this package yourself.',
    ),
    BundleProblem.unknownChoir => _(
      'Önce koronun paketini aç.',
      'Open your choir\'s package first.',
    ),
    BundleProblem.wrongChoir => _(
      'Bu paket başka bir şefe ait.',
      'This package belongs to another conductor.',
    ),
    BundleProblem.notForYou => _(
      'Bu dosya sana gönderilmemiş.',
      'This file was not meant for you.',
    ),
  };

  String bundleOutcome(BundleOutcome o) => switch (o) {
    BundleOutcome.needsJoin => joinTitle,
    BundleOutcome.choirUpdated => _('Koro güncellendi.', 'Choir updated.'),
    BundleOutcome.takeReceived => _(
      'Kayıt dinleme sırasına eklendi.',
      'Take added to your listening queue.',
    ),
    BundleOutcome.feedbackReceived => _(
      'Şefin geri bildirimi geldi.',
      'Your conductor\'s feedback is here.',
    ),
    BundleOutcome.nothingNew => _('Yeni bir şey yok.', 'Nothing new.'),
  };

  // Choir screen
  String get assignments => _('Ödevler', 'Assignments');
  String get noAssignments => _('Henüz ödev yok.', 'No assignments yet.');
  String get noAssignmentsSinger => _(
    'Henüz ödev yok. Şef yeni paket gönderince buradan aç.',
    'No assignments yet. Open the next package your conductor sends.',
  );
  String get newAssignment => _('Yeni ödev', 'New assignment');
  String get library => _('Kaynaklar', 'Library');
  String get listeningQueue => _('Dinleme sırası', 'Listening queue');
  String queueCount(int n) => n == 0
      ? _('Bekleyen kayıt yok', 'No takes waiting')
      : _('$n kayıt bekliyor', n == 1 ? '1 take waiting' : '$n takes waiting');
  String get shareChoir => _('Koro paketini paylaş', 'Share the choir package');
  String get shareChoirSub =>
      _('Ödev ve kaynakları gönder', 'Send assignments and library');
  String get singers => _('Koristler', 'Singers');
  String get singersEmpty => _(
    'Koristler ilk kayıtlarını gönderince burada görünür.',
    'Singers appear here once they send their first take.',
  );
  String get leaveChoir => _('Bu cihazdan kaldır', 'Remove from this device');
  String get leaveTitle =>
      _('Koro bu cihazdan silinsin mi?', 'Remove this choir from this device?');
  String get leaveBody => _(
    'Ödevler, kayıtlar ve kaynaklar bu cihazdan silinir. Geri alınamaz.',
    'Assignments, takes and library items are deleted from this device. This cannot be undone.',
  );
  String get cancel => _('Vazgeç', 'Cancel');
  String get delete => _('Sil', 'Delete');

  // Due dates
  String dueLabel(DateTime now, DateTime due) {
    final local = due.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final days = day.difference(today).inDays;
    if (now.isAfter(due)) return _('Süresi geçti', 'Past due');
    if (days == 0) return _('Bugün son gün', 'Due today');
    if (days == 1) return _('Yarın son gün', 'Due tomorrow');
    return _('$days gün kaldı', '$days days left');
  }

  /// (big number, the words under it) for the due shape; null when the
  /// sentence itself is the message (today, tomorrow, past due).
  (String, String)? dueCount(DateTime now, DateTime due) {
    final local = due.toLocal();
    final days = DateTime(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (now.isAfter(due) || days < 2) return null;
    return ('$days', _('gün kaldı', 'days left'));
  }

  String get generalTags => _('Genel', 'Overall');
  String get replayStart => _('Başa dön', 'Back to the start');
  String get eyebrowChoir => _('Birlikte söyle', 'Sing together');
  String get myChoirs => _('Korolarım', 'My choirs');
  String get memberTag => _('Üye', 'Member');
  String get conductorTag => _('Şef', 'Conductor');
  String get goToChoir => _('Koroya git', 'Go to the choir');
  String get joinAnother => _('Başka bir koroya katıl', 'Join another choir');
  String get openInvite => _('Davet dosyasını aç', 'Open the invite file');
  String get inviteHint => _(
    'Davet dosyasını açarak koronun çalışma alanına katıl.',
    'Open the invite file to join your choir\'s space.',
  );
  String get emptyHeadline =>
      _('Sesin, birlikte\ndaha güçlü.', 'Your voice,\nstronger together.');
  String get emptyBody => _(
    'Henüz bir koroya katılmadın. Şefinden gelen davet dosyasını açarak başlayabilirsin.',
    'You have not joined a choir yet. Open the invite file from your conductor to begin.',
  );
  String get workspace => _('Çalışma alanın', 'Your space');
  String get latestWork => _('Son ödev', 'Latest assignment');
  String get openWork => _('Ödevi aç', 'Open assignment');
  String get thisPiece => _('Bu ödevdeki eser', 'In this assignment');
  String get thisPieces => _('Bu ödevdeki eserler', 'In this assignment');
  String get deviceOnly => _('Bu cihazdaki bilgiler', 'Stored on this device');
  String get openWorkFile => _('Ödev dosyası aç', 'Open an assignment file');
  String get crumbMember => _('Koro / Üye', 'Choir / Member');
  String get crumbConductor =>
      _('Koro / Şef çalışma alanı', 'Choir / Conductor');
  String crumbWork(String choir) => _('$choir / Ödev', '$choir / Assignment');
  String crumbPractice(String choir) =>
      _('$choir / Çalış', '$choir / Practice');
  String crumbArchive(String choir) => _('$choir / Arşiv', '$choir / Archive');
  String crumbConductorOf(String choir) =>
      _('$choir / Şef', '$choir / Conductor');
  String get crumbNewPiece => _('Yeni ödev / Eser', 'New assignment / Piece');
  String get crumbReview =>
      _('Şef / Kayıt değerlendirme', 'Conductor / Review');
  String get workSummary => _('Ödev özeti', 'Assignment summary');
  String get conductorWork => _('Şefin ödevi', 'Your assignment');
  String get seeSubmissions => _('Gönderimleri gör', 'See submissions');
  String endsOn(String date) => _('Bitiş: $date', 'Ends $date');
  String get submissions => _('Gönderimler', 'Submissions');
  String get workInfo => _('Ödev bilgileri', 'Details');
  String get submissionSummary => _('Gönderim özeti', 'Submission summary');
  String get takes => _('Kayıtlar', 'Takes');
  String get openForFeedback =>
      _('Geri bildirim için bir kayıt aç.', 'Open a take to give feedback.');
  String get openQueue => _('Dinleme sırasını aç', 'Open the listening queue');
  String partShort(PartProgress p) => _(
    '${p.toReview} bekliyor · ${p.accepted} kabul · ${p.notSent} gönderilmedi',
    '${p.toReview} waiting · ${p.accepted} accepted · ${p.notSent} not sent',
  );
  String get workingOnPiece => _('Eser üzerinde çalış', 'Work on this piece');
  String get feedbackTagLabel => _('Geri bildirim', 'Feedback');
  String get conductorReplied =>
      _('Şefin geri bildirdi', 'Your conductor replied');
  String practiseWith(String title) => _('$title ile çalış', 'Practise $title');
  String get otherPieces => _('Diğer eserler', 'Other pieces');
  String get partLabel => _('Partin', 'Your part');
  String get goToSetup => _('Kayıt hazırlığına geç', 'Go to recording setup');
  String get crumbSetup => _('Kayıt / Hazırlık', 'Recording / Setup');
  String get crumbNeedsHeadphones =>
      _('Kayıt / Kulaklık gerekli', 'Recording / Headphones needed');
  String get crumbBluetooth => _('Kayıt / Bluetooth', 'Recording / Bluetooth');
  String get setupCaption => _('Kayıt hazırlığı', 'Recording setup');
  String get onePhoneHeadline =>
      _('Tek telefon yeter.', 'One phone is enough.');
  String get onePhoneBody => _(
    'Kayıt boyunca kulaklığını takılı tut.',
    'Keep your headphones on while recording.',
  );
  String get wiredReady =>
      _('Kablolu kulaklık bağlı.', 'Wired headphones connected.');
  String get readyToGo => _('Kayıt için hazırsın.', 'You are ready to record.');
  String get speakerLeak => _(
    'Hoparlörden yayın mikrofonuna girer.',
    'Speaker sound leaks into the mic.',
  );
  String get plugHeadphones => _('Kulaklık tak.', 'Plug in headphones.');
  String get btDelay =>
      _('Bluetooth kulaklık gecikme ekler.', 'Bluetooth headphones add delay.');
  String get btHint => _(
    'Gerekirse kayıttan sonra hizalarsın.',
    'You can align the take afterwards if needed.',
  );
  String get unknownRoute =>
      _('Kulaklık görünmüyor.', 'No headphones detected.');
  String get unknownHint =>
      _('Takılıysa devam et.', 'Continue if they are plugged in.');
  String get measureFrom => _('Ölçü', 'Bar');
  String get measureTo => _('Ölçüye', 'To bar');
  String get recordingNow => _('Kayıt alınıyor', 'Recording');
  String get singAlong => _(
    'Kendi partini dinle, koronla söyle.',
    'Listen to your part and sing along.',
  );
  String get listenBack => _('Kaydını dinle', 'Listen to your take');
  String get duetOver =>
      _('Üstüne ikinci parti söyle', 'Sing a second part over it');
  String get duetTitle => _('Kendinle düet', 'Duet with yourself');
  String get duetLocal => _(
    'Bu düet yalnız bu cihazda; koroya gönderilmez ve bu ekrandan çıkınca '
        'silinir. İlk kaydın gönderilmek için hâlâ geri dönebilirsin.',
    'This duet stays on this device; it is not sent to the choir and is '
        'deleted when you leave this screen. Go back to send your first take.',
  );
  String get duetBack => _('İlk kayda dön', 'Back to the first take');
  String get crumbTakeCheck => _('Kayıt kontrolü', 'Take check');
  String get takeReady => _('Kayıt hazır', 'Take ready');
  String get yourTake => _('Kaydın', 'Your take');
  String get alignHeading =>
      _('Kayıt ile eşliği hizala', 'Align take and accompaniment');
  String get alignExplain => _(
    'Girişin geç kaldıysa sağa, erkense sola al. Başlangıç noktası yazılım tahminidir; kulağınla ayarla.',
    'If you come in late move right, early move left. The start is a software estimate; set it by ear.',
  );
  String get alignLabel => _('Hizalama', 'Alignment');
  String get earlier => _('Daha erken', 'Earlier');
  String get later => _('Daha geç', 'Later');
  String get sentRecording => _('Gönderilen kayıt', 'Submitted take');
  String get addMomentNote =>
      _('Bu ana geri bildirim ekle', 'Add feedback at this moment');
  String feedbackFor(String name) => _(
    '$name için geri bildiriminizi yazın…',
    'Write your feedback for $name…',
  );
  String get voiceFeedback =>
      _('Sesli geri bildirim kaydet', 'Record voice feedback');
  String get sendFeedback => _('Geri bildirimi gönder', 'Send feedback');
  String get howDidItGo =>
      _('Bu kayıt için kararın?', 'Your decision on this take?');
  String get momentNoteHint =>
      _('Bu an için not (isteğe bağlı)', 'A note for this moment (optional)');
  String get searchLibrary => _('Kaynaklarda ara', 'Search the library');
  String get filterAll => _('Tümü', 'All');
  String get archiveEyebrow => _('Koro arşivi', 'Choir archive');
  String get archiveHeadline =>
      _('Çalışmanın\nyanında dursun.', 'Keep it close\nto your practice.');
  String get resourceTypes => _('Kaynak türleri', 'Resource types');
  String get addResourceCta => _('Kaynak ekle', 'Add a resource');
  String get noMatches => _('Eşleşen kaynak yok.', 'Nothing matches.');
  String get startFromMidi => _('MIDI\'den başla', 'Start from MIDI');
  String get midiHint => _(
    'Eseri ve partileri dosyadan aktar.',
    'Bring the work and parts from a file.',
  );
  String get voicingTitle => _('Sesler / Düzenleme', 'Voices / Scoring');
  String get rangeHeading => _('Ölçü aralığı', 'Bar range');
  String get rangeStart => _('Başlangıç', 'Start');
  String get rangeEnd => _('Bitiş', 'End');
  String get workNote => _('Ödev notu', 'Assignment note');
  String get workNoteHint =>
      _('Korona bir not ekle…', 'Add a note for your choir…');
  String get createWork => _('Ödevi oluştur', 'Create assignment');
  String get piecesHint => _(
    'Birden fazla eser ekleyebilir, her biri için ölçü aralığı seçebilirsin.',
    'Add several pieces and choose a bar range for each.',
  );
  String get choirUpdates => _('Koro güncellemeleri', 'Choir updates');
  String get seeAssignment => _('Ödevi gör', 'See assignment');
  String get practiseMixer =>
      _('Pratik yap (MIDI mikser)', 'Practise (MIDI mixer)');
  String get practiceTitle => _('Pratik', 'Practice');
  String get readyToRecord => _('Kayıt için hazırım', 'Ready to record');
  String get startTake => _('Kaydı başlat', 'Start recording');
  String get notSentYet => _('Henüz gönderilmedi', 'Not sent yet');
  String get dueShort => _('Son gönderim', 'Due');
  String get choirLabel => _('Koro', 'Choir');
  String get beforeTitle => _('Kayıttan önce', 'Before you record');
  String get beforeBody => _(
    'En iyi sonuç için birkaç küçük kontrol yapalım.',
    'A few quick checks for the best take.',
  );
  String get bluetoothCardTitle => _('Kablolu mu?', 'Wired?');
  String get bluetoothCardBody => _(
    'Bluetooth gecikme yapabilir. Varsa kablolu kulaklığı tercih et.',
    'Bluetooth can add delay. Prefer wired headphones if you have them.',
  );
  String get bluetoothWarnTitle => _('Kulaklık uyarısı', 'Headphone note');
  String get speakerTitle => _('Hoparlör kapalı olmalı', 'Speaker must be off');
  String get headphonesReadyTitle =>
      _('Kulaklık bağlı', 'Headphones connected');
  String get headphonesUnknownTitle =>
      _('Kulaklık takılı mı?', 'Headphones on?');
  String get reviewReady => _(
    'Kaydın hazır. Dinle ve kontrol et.',
    'Your take is ready. Listen and check.',
  );
  String get accompaniedPreview =>
      _('Eşlikli önizleme', 'Preview with accompaniment');
  String get alignEarly => _('Önde', 'Early');
  String get alignCentre => _('Hizalı', 'In time');
  String get alignLate => _('Geride', 'Late');
  String get listenTitle => _('Ödevi dinle', 'Listen to the take');
  String get feedbackHeading => _('Geri bildirim', 'Feedback');
  String get addMark => _('Not ekle', 'Add a note');
  String get markThisMoment => _('Bu ana not ekle', 'Note this moment');
  String get voiceCorrection =>
      _('Sesli not ile düzeltme oku', 'Sing the correction as a voice note');
  String get commentOptional =>
      _('Yorumun (isteğe bağlı)', 'Your comment (optional)');
  String get titleExample => _('Örn: Kasım 1. hafta', 'For example: Week 1');
  String get publishShort => _('Ödevi yayınla', 'Publish assignment');
  String tempoPercent(int p) => '%$p';
  String get tempoCaption => _('Hız', 'Tempo');
  String get otherParts => _('Diğer partiler', 'Other parts');
  String get noDue => _('Son tarih yok', 'No due date');
  String dueToday(String title, String label) =>
      _('Koro ödevi: $title · $label', 'Choir work: $title · $label');
  String piecesDone(int done, int total) =>
      _('$done / $total eser gönderildi', '$done of $total pieces sent');

  // Editor
  String get assignmentTitle => _('Ödev başlığı', 'Assignment title');
  String get parts => _('Partiler', 'Parts');
  String get dueDate => _('Son gönderim', 'Due');
  String get chooseDue => _('Tarih seç', 'Choose a date');
  String get noteToChoir =>
      _('Koroya not (isteğe bağlı)', 'Note to the choir (optional)');
  String get pieces => _('Eserler', 'Pieces');
  String get addPiece => _('Eser ekle', 'Add a piece');
  String get addPieceHint => _(
    'Birden fazla eser isteyebilirsin; her biri ayrı kaydedilir.',
    'You can ask for several pieces; each is recorded separately.',
  );
  String get publish => _('Yayınla ve paylaş', 'Publish and share');
  String get needTitlePartPiece => _(
    'Başlık, en az bir parti ve bir eser gerekli.',
    'Add a title, at least one part and one piece.',
  );

  // Piece editor
  String get pieceTitle => _('Eserin adı', 'Piece title');
  String get howSung => _('Nasıl okunacak?', 'How should it be sung?');
  String modeName(PieceMode m) => switch (m) {
    PieceMode.solfege => _('Solfej', 'Solfège'),
    PieceMode.lyrics => _('Sözlü', 'With lyrics'),
  };
  String modeHint(PieceMode m) => switch (m) {
    PieceMode.solfege => _('Nota değerleriyle oku.', 'Read it on the notes.'),
    PieceMode.lyrics => _('Sözleriyle söyle.', 'Sing it with the words.'),
  };
  String get range => _('Hangi bölüm?', 'Which passage?');
  String get fromMeasure => _('Ölçü', 'From bar');
  String get toMeasure => _('Ölçüye', 'To bar');
  String get wholeWork =>
      _('Boş bırakırsan eserin tamamı.', 'Leave empty for the whole work.');
  String get sectionNote => _(
    'Ya da yazıyla (B harfinden sona)',
    'Or in words (letter B to the end)',
  );
  String get midiFile => _('MIDI dosyası', 'MIDI file');
  String get chooseMidi => _('MIDI seç', 'Choose MIDI');
  String midiSummary(int measures, int tracks) =>
      _('$measures ölçü · $tracks kanal', '$measures bars · $tracks tracks');
  String get withAccompaniment =>
      _('Eşlikli kayıt iste', 'Ask for an accompanied take');
  String get accompanimentHint => _(
    'Korist MIDI\'yi kulaklıktan duyar; kayıt eşlikle birlikte gelir.',
    'The singer hears the MIDI on headphones; the take arrives with it.',
  );
  String get partMap =>
      _('Kanallar hangi partiye ait?', 'Which part is each track?');
  String get accompanimentTrack => _('Eşlik', 'Accompaniment');
  String get rightsTitle =>
      _('Bu dosyayı paylaşma hakkın', 'Your right to share this file');
  String rightsName(RightsDeclaration r) => switch (r) {
    RightsDeclaration.ownRecording => _('Kendim hazırladım', 'I made it'),
    RightsDeclaration.licensed => _('Lisansım var', 'I hold a licence'),
    RightsDeclaration.publicDomain => _('Kamu malı', 'Public domain'),
    RightsDeclaration.unknown => _('Bilmiyorum', 'I don\'t know'),
  };
  String get rightsBlocked => _(
    'Hakkı belirsiz dosya koroya dağıtılamaz.',
    'A file with unclear rights cannot go out to the choir.',
  );
  String get midiBad =>
      _('Bu MIDI dosyası okunamadı.', 'This MIDI file could not be read.');
  String get rangeBad =>
      _('Bu ölçüler dosyada yok.', 'Those bars are not in this file.');
  String get savePiece => _('Eseri ekle', 'Add piece');

  // Assignment
  String sectionText(AssignmentPiece p) {
    if (p.fromMeasure != null) {
      return _(
        'Ölçü ${p.fromMeasure}–${p.toMeasure}',
        'Bars ${p.fromMeasure}–${p.toMeasure}',
      );
    }
    return p.sectionNote.isNotEmpty ? p.sectionNote : _('Tamamı', 'Whole work');
  }

  String get accompanied => _('Eşlikli', 'Accompanied');
  String get unaccompanied => _('Eşliksiz', 'Unaccompanied');
  String get practise => _('Çalış', 'Practise');
  String get record => _('Kaydet', 'Record');
  String get recordAgain => _('Yeniden kaydet', 'Record again');
  String get listen => _('Dinle', 'Listen');
  String get sendToConductor => _('Şefe gönder', 'Send to conductor');
  String get deleteTake => _('Kaydı sil', 'Delete take');
  String get notYours => _(
    'Bu ödev senin partin için değil.',
    'This assignment is not for your part.',
  );

  String statusName(SubmissionStatus? s) => switch (s) {
    null => _('Kaydedilmedi', 'Not recorded'),
    SubmissionStatus.draft => _('Gönderilmedi', 'Not sent'),
    SubmissionStatus.submitted => _('Gönderildi', 'Sent'),
    SubmissionStatus.listened => _('Dinlendi', 'Listened to'),
    SubmissionStatus.forwarded => _('Şefe gönderildi', 'Sent to conductor'),
    SubmissionStatus.accepted => _('Kabul edildi', 'Accepted'),
    SubmissionStatus.revisionRequested => _('Tekrar isteniyor', 'Please redo'),
  };

  String get lateTag => _('Son tarihten sonra', 'After the due date');
  String get sharedFile =>
      _('Dosya paylaşıma hazır.', 'The file is ready to share.');
  String takeKindName(TakeKind k) => switch (k) {
    TakeKind.accompaniedMix => accompanied,
    TakeKind.unaccompanied => unaccompanied,
    TakeKind.imported => _('Başka cihazdan', 'From another device'),
  };

  // Practice
  String get myPart => _('Partim', 'My part');
  String get fullChoir => _('Tüm koro', 'Full choir');
  // Accompanied part learning (PartStep)
  String get stepsTitle => _('Eşlikle öğrenme', 'Learn with the choir');
  String get stepsBody =>
      _('Destek adım adım azalır.', 'Support fades step by step.');
  String stepName(PartStep s) => switch (s) {
    PartStep.listen => _('Dinle', 'Listen'),
    PartStep.lead => _('Partin önde', 'Part in front'),
    PartStep.together => _('Birlikte söyle', 'Sing along'),
    PartStep.carry => _('Partin kısık', 'Part faint'),
    PartStep.alone => _('Partin yok', 'Part missing'),
  };
  String stepHow(PartStep s) => switch (s) {
    PartStep.listen => _(
      'Söyleme. Tüm sesler eşit; kendi partini dokunun içinde takip et.',
      'Do not sing. All parts are even; follow your line inside the texture.',
    ),
    PartStep.lead => _(
      'Partin önde, hız %80. "u" ile birlikte söyle; önce perdeler otursun.',
      'Your part in front at 80% tempo. Sing along on "oo"; let the pitches settle first.',
    ),
    // KORO-EX-01 Faz 2a: mouthing first is a hint on this step, not a
    // ladder step of its own (the reached step is stored by index).
    PartStep.together => _(
      'Normal hız, sözlerle. Partin hâlâ duyuluyor. İlk turda sözleri '
          'sessizce, ritimde dudakla; sonra sesli söyle.',
      'Full tempo, with the words. Your part is still there. On the first '
          'pass, mouth the words silently in rhythm; then sing them.',
    ),
    PartStep.carry => _(
      'Partin çok kısık: partini sen taşıyorsun. Kaydığın yeri işaretle, döngüye al.',
      'Your part is faint: you carry it. Note where you slip and loop it.',
    ),
    PartStep.alone => _(
      'Partin yok. Diğer seslere karşı tek başına tut; bu, provaya hazır olduğunun işaretidir.',
      'Your part is gone. Hold it alone against the others; this is the sign you are ready for rehearsal.',
    ),
  };
  String stepCount(PartStep s) => _(
    '${s.index + 1}/${PartStep.values.length}. basamak',
    'Step ${s.index + 1} of ${PartStep.values.length}',
  );
  String get nextStep => _('Sonraki basamak', 'Next step');
  String get ownMix => _('Kendi ayarın', 'Your own mix');
  String get chooseOwnPart =>
      _('Basamaklar için partini seç.', 'Choose your part to use the steps.');

  String get ownVolume => _('Kendi partin', 'Your part');
  String get othersVolume => _('Diğer sesler', 'Other voices');
  String get metronome => _('Metronom', 'Metronome');
  String tempoLabel(int percent) => _('Hız %$percent', 'Tempo $percent%');
  String get loop => _('Bölümü döngüye al', 'Loop this passage');
  String get countIn => _('Ön sayım', 'Count-in');
  String get preparing => _('Hazırlanıyor…', 'Preparing…');
  String get play => _('Çal', 'Play');
  String get pause => _('Duraklat', 'Pause');
  String get synthNotice => _(
    'Sesler uygulamada üretilir; piyano kaydı değildir.',
    'Sounds are generated by the app; this is not a piano recording.',
  );
  String get renderFailed =>
      _('Bu bölüm hazırlanamadı.', 'This passage could not be prepared.');
  String get tooLong => _(
    'Bölüm çok uzun; daha kısa bir aralık seç.',
    'Too long; choose a shorter passage.',
  );
  String get noMidi =>
      _('Bu eser için MIDI yok.', 'There is no MIDI for this piece.');

  // Take
  String get recordTake => _('Kayıt', 'Recording');
  String get headphonesTitle => _('Tek telefon yeter', 'One phone is enough');
  String get headphonesBody => _(
    'MIDI kulaklığından çalar, mikrofon yalnız sesini alır. Bitince ikisi birleşir ve şefe eşlikli kayıt gider. İkinci cihaz gerekmez.',
    'The MIDI plays in your headphones and the mic takes only your voice. Afterwards they are joined, so the conductor gets an accompanied take. No second device.',
  );
  String routeText(int advice) => switch (advice) {
    0 => _('Kablolu kulaklık bağlı.', 'Wired headphones connected.'),
    1 => _(
      'Bluetooth kulaklık gecikme ekler. Mümkünse kablolu kullan; gerekirse kayıttan sonra hizalarsın.',
      'Bluetooth adds delay. Use wired if you can; you can align the take afterwards.',
    ),
    2 => _(
      'Kulaklık görünmüyor. Takılıysa devam et.',
      'No headphones detected. Continue if they are plugged in.',
    ),
    _ => _(
      'Hoparlörde eşlik mikrofona girer. Kulaklık tak.',
      'On the speaker, the accompaniment would leak into the mic. Plug in headphones.',
    ),
  };
  String get checkAgain => _('Yeniden kontrol et', 'Check again');
  String get headphonesOn => _('Kulaklık takılı', 'Headphones are on');
  String get addFromDevice =>
      _('Başka cihazdaki kaydı ekle', 'Add a take from another device');
  String get singHint => _(
    'Hazır olunca başla. Önce ölçü sayımı gelir.',
    'Start when ready. A bar of counting comes first.',
  );
  String get startRecording => _('Kaydı başlat', 'Start recording');
  String get stopRecording => _('Bitir', 'Finish');
  String get recording => _('Kayıt sürüyor', 'Recording');
  String get mixing =>
      _('Eşlikle birleştiriliyor…', 'Joining with the accompaniment…');
  String get interrupted => _(
    'Kayıt kesildi (kulaklık çıktı ya da arama geldi). Baştan al.',
    'The take was interrupted (headphones removed, or a call). Start again.',
  );
  String get takeFailed => _(
    'Kayıt tamamlanamadı. Yeniden dene.',
    'The take could not be finished. Try again.',
  );
  String get micDenied => _(
    'Mikrofon izni gerekli. Ayarlardan aç.',
    'Microphone access is needed. Turn it on in Settings.',
  );
  String get alignTitle => _(
    'Sesin eşlikle aynı mı?',
    'Is your voice in time with the accompaniment?',
  );
  String get alignBody => _(
    'Geride kaldıysa sağa, öndeyse sola al. Otomatik ölçülmez, kulağınla ayarla.',
    'If you sound late, move right; early, move left. This is not measured; set it by ear.',
  );
  String alignValue(int ms) => ms == 0
      ? _('Düzeltme yok', 'No correction')
      : _(
          '${ms.abs()} ms ${ms > 0 ? 'öne' : 'geriye'}',
          '${ms.abs()} ms ${ms > 0 ? 'earlier' : 'later'}',
        );
  String get keepTake => _('Bu kaydı sakla', 'Keep this take');
  String get consentTitle => _('Kayıt izni', 'Recording consent');
  String get consentBody => _(
    'Sesin bu cihaza kaydedilir ve yalnız sen paylaşırsan şefe gider. Kaydı göndermeden silebilirsin. 18 yaşından küçüksen velinin iznini al.',
    'Your voice is saved on this device and reaches the conductor only if you share it. You can delete a take before sending. Under 18? Get a parent\'s or guardian\'s permission.',
  );
  String get agree => _('Anladım, kabul ediyorum', 'I understand and agree');
  String tooLongTake(int minutes) => _(
    'Kayıt en fazla $minutes dakika olabilir.',
    'A take can be at most $minutes minutes.',
  );
  String get fileBad =>
      _('Bu ses dosyası açılamadı.', 'This audio file could not be opened.');

  // Review
  String get reviewTake => _('Kaydı dinle', 'Listen to the take');
  String get speed => _('Hız', 'Speed');
  String get markHere => _('Bu ana işaretle', 'Mark this moment');
  String get yourComment => _('Yorumun', 'Your comment');
  String get voiceNote => _('Sesli düzeltme', 'Voice correction');
  String get voiceNoteHint => _(
    'Doğrusunu kendi sesinle söyle.',
    'Sing or say it the right way yourself.',
  );
  String get recordVoice => _('Sesini kaydet', 'Record your voice');
  String get stopVoice => _('Kaydı bitir', 'Stop recording');
  String get removeVoice => _('Sesli notu kaldır', 'Remove voice note');
  String get accept => _('Kabul et', 'Accept');
  String get askRedo => _('Tekrar iste', 'Ask for a redo');
  String get needFeedback => _(
    'Yorum, etiket, işaret ya da sesli not ekle.',
    'Add a comment, tag, mark or voice note.',
  );
  String tagName(FeedbackTag t) => switch (t) {
    FeedbackTag.pitch => _('Perde', 'Pitch'),
    FeedbackTag.rhythm => _('Ritim', 'Rhythm'),
    FeedbackTag.entry => _('Giriş', 'Entry'),
    FeedbackTag.breath => _('Nefes', 'Breath'),
    FeedbackTag.breathLeak => _('Nefes kaçağı', 'Breath leak'),
    FeedbackTag.diction => _('Söz', 'Diction'),
    FeedbackTag.dynamics => _('Nüans', 'Dynamics'),
    FeedbackTag.wellDone => _('İyi iş', 'Well done'),
  };
  String get progress => _('Durum', 'Status');
  String partProgress(PartProgress p) => _(
    '${p.singers} kişi · ${p.accepted} kabul · ${p.toReview} bekliyor · ${p.revisionRequested} tekrar · ${p.notSent} gönderilmedi',
    '${p.singers} singers · ${p.accepted} accepted · ${p.toReview} waiting · ${p.revisionRequested} redo · ${p.notSent} not sent',
  );
  String get rosterLimit => _(
    'Yalnız en az bir kayıt gönderen koristler sayılır.',
    'Only singers who have sent at least one take are counted.',
  );
  String get resendFeedback => _('Geri bildirimi paylaş', 'Share feedback');
  String get reviewDone => _(
    'Geri bildirim hazır. Koriste gönder.',
    'Feedback is ready. Send it to the singer.',
  );

  // Feedback view
  String get feedbackTitle =>
      _('Şefin geri bildirimi', 'Conductor\'s feedback');
  String get practiseThis => _('Bununla çalış', 'Practise this');
  String get playVoiceNote => _('Şefin sesini dinle', 'Hear your conductor');

  // Library
  String kindName(ResourceKind k) => switch (k) {
    ResourceKind.score => _('Notalar', 'Scores'),
    ResourceKind.rehearsalRecording => _(
      'Ders kayıtları',
      'Rehearsal recordings',
    ),
    ResourceKind.note => _('Notlar', 'Notes'),
  };
  String get addResource => _('Ekle', 'Add');
  String get libraryEmpty => _('Henüz kaynak yok.', 'Nothing here yet.');
  String get resourceTitle => _('Başlık', 'Title');
  String get resourceText => _('Not', 'Note');
  String get chooseFile => _('Dosya seç', 'Choose a file');
  String get rehearsalDay => _('Ders günü', 'Rehearsal day');
  String get save => _('Kaydet', 'Save');
  String get personalOnly => _(
    'Bu kayıt yalnız sende kalır; koroya şefin paketi gider.',
    'This stays with you; only the conductor\'s package goes to the choir.',
  );
  String get shareLibraryHint => _(
    'Koroya ulaşması için koro paketini yeniden paylaş.',
    'Share the choir package again so the choir gets this.',
  );
  String get cannotOpen =>
      _('Bu dosya açılamadı.', 'This file could not be opened.');
  String by(String name) => _('Ekleyen: $name', 'Added by $name');

  // Online choir (CHOIR-B1, ADR-041)
  String get onlineTitle => _('Çevrimiçi koro', 'Online choir');
  String get onlineBody => _(
    'Şef koroyu kurar, sen davet koduyla katılırsın. Şef onaylayınca partin belirlenir.',
    'The conductor sets up the choir and you join with an invite code. Once approved, your part is set.',
  );
  String get signIn => _('Giriş yap', 'Sign in');
  String get signOut => _('Çıkış yap', 'Sign out');
  String get deleteAccount => _('Hesabı sil', 'Delete account');
  String get deleteAccountBody => _(
    'Hesabın kalıcı olarak silinir: koro üyeliklerin, katılma isteklerin, '
        'gönderdiğin kayıtlar (koronun Drive\'ındakiler dahil), yazdığın notlar '
        've geri bildirimler. Bu geri alınamaz. Şefsen önce koronu silmelisin.',
    'Your account is deleted for good: your choir memberships, join requests, '
        'the takes you sent (including those in the choir\'s Drive), and the '
        'notes and feedback you wrote. This cannot be undone. If you conduct a '
        'choir, delete it first.',
  );
  String get accountDeleted =>
      _('Hesabın silindi.', 'Your account was deleted.');
  String get signInTitle => _('E-postayla giriş', 'Sign in with email');
  String get appleTitle => _('Apple ile giriş', 'Sign in with Apple');
  String get appleBody => _(
    'Apple kimliğinle tek dokunuşla girersin. İstersen e-postanı Apple gizler.',
    'Sign in with your Apple ID in one tap. Apple can hide your email if you like.',
  );
  String get continueWithApple =>
      _('Apple ile devam et', 'Continue with Apple');
  String get googleTitle => _('Google ile giriş', 'Sign in with Google');
  String get googleBody => _(
    'Google hesabını seçip girersin. E-postanı ve adını yalnız hesap için '
        'kullanırız.',
    'Choose your Google account to sign in. We use your email and name only '
        'for your account.',
  );
  String get googleWaiting => _(
    'Girişi tarayıcıda tamamla. Uygulama açılınca buradan devam edersin.',
    'Finish signing in in your browser. You continue here when the app '
        'opens again.',
  );
  String get googleNotOpened => _(
    'Google girişi açılamadı. Tekrar dene ya da e-postayla gir.',
    'Google sign-in did not open. Try again or sign in with email.',
  );
  String get continueWithGoogle =>
      _('Google ile devam et', 'Continue with Google');
  String get consentText => _(
    'Gizlilik politikasını ve KVKK aydınlatma metnini okudum. Çevrimiçi koro '
        'için e-postam, adım ve gönderdiğim kayıtların yurt dışındaki '
        'sunuculara (Supabase, Hindistan; Resend, Japonya; koronun Google '
        'Drive\'ı) aktarılmasına açık rıza veriyorum.',
    'I have read the privacy policy. For the online choir I consent to my '
        'email, name and the takes I send being transferred to servers outside '
        'Türkiye (Supabase, India; Resend, Japan; the choir\'s Google Drive).',
  );
  String get privacyLink =>
      _('Gizlilik politikası ve KVKK metni', 'Privacy policy');
  String get privacyUrl => _(
    'https://vocalart.app/gizlilik.html',
    'https://vocalart.app/privacy.html',
  );
  String get signInBody => _(
    'E-posta adresine 6 haneli bir kod göndereceğiz. Şifre yok.',
    'We will email you a 6-digit code. No password.',
  );
  String get emailField => _('E-posta adresin', 'Your email');
  String get sendCode => _('Kodu gönder', 'Send the code');
  String codeSentTo(String email) =>
      _('$email adresine gelen kodu yaz.', 'Enter the code sent to $email.');
  String get codeField => _('6 haneli kod', '6-digit code');
  String get verify => _('Giriş yap', 'Sign in');
  String get otherEmail => _('Başka adres', 'Different email');
  String signedInAs(String email) =>
      _('$email olarak girildi', 'Signed in as $email');
  String get joinWithCode => _('Kodla katıl', 'Join with a code');
  String get joinCodeTitle => _('Koroya katıl', 'Join a choir');
  String get joinCodeBody => _(
    'Şefin paylaştığı 8 karakterlik kodu yaz ya da QR kodunu okut.',
    'Type the 8-character code from your conductor or scan their QR code.',
  );
  String get inviteCodeField => _('Davet kodu', 'Invite code');
  String get scanQr => _('QR kodunu okut', 'Scan the QR code');
  String get scanTitle =>
      _('QR kodunu çerçeveye al', 'Fit the QR code in the frame');
  String get notAnInvite =>
      _('Bu bir davet kodu değil.', 'That is not an invite code.');
  String get findChoir => _('Koroyu bul', 'Find the choir');
  String get sendRequest => _('Katılma isteği gönder', 'Ask to join');
  String get partOptional => _(
    'Hangi partide söylüyorsun? Şef değiştirebilir.',
    'Which part do you sing? Your conductor can change it.',
  );
  String get requestSent => _(
    'İstek gönderildi. Şef onaylayınca koro burada açılır.',
    'Request sent. The choir opens here once your conductor approves.',
  );
  String get waitingApproval =>
      _('Şef onayı bekleniyor', 'Waiting for approval');
  String get cancelRequest => _('İsteği geri al', 'Withdraw request');
  String get myOnlineChoirs => _('Korolarım', 'My choirs');
  String get deviceChoirs => _('Bu cihazdaki korolar', 'Choirs on this device');
  String get createOnline => _('Koro kur', 'Set up a choir');
  String get created => _(
    'Koro kuruldu. Şimdi koristleri davet et.',
    'Choir set up. Now invite your singers.',
  );
  String get inviteTitle => _('Davet et', 'Invite');
  String get inviteBody => _(
    'Koristler kodu yazar ya da QR\'ı okutur. Her istek senin onayına düşer.',
    'Singers type the code or scan the QR. Every request waits for your approval.',
  );
  String inviteExpires(DateTime at) => _(
    'Son gün ${at.day}.${at.month}.${at.year}',
    'Valid until ${at.year}-${at.month}-${at.day}',
  );
  String inviteUses(int uses, int? max) => max == null
      ? _('$uses kişi kullandı', 'Used by $uses')
      : _('$uses / $max kullanıldı', '$uses of $max used');
  String get shareCode => _('Kodu paylaş', 'Share the code');
  String shareMessage(String choir, String code) => _(
    '$choir korosuna Vocalart\'ta katıl: davet kodu $code',
    'Join $choir on Vocalart with invite code $code',
  );
  String get newCode => _('Yeni kod oluştur', 'Make a new code');
  String get revokeCode => _('Kodu iptal et', 'Revoke the code');
  String get noActiveCode => _('Geçerli kod yok.', 'No valid code.');
  String get requestsTitle => _('Katılma istekleri', 'Join requests');
  String wantsPart(ChoirPart? p) => p == null
      ? _('Parti seçmedi', 'No part chosen')
      : _('${partName(p)} istiyor', 'Asks for ${partName(p)}');
  String get approve => _('Onayla', 'Approve');
  String get decline => _('Reddet', 'Decline');
  String get approvePartHint => _('Partisini sen belirle.', 'Set their part.');
  String get noPart => _('Partisiz', 'No part');
  String get sectionLeader => _('Partisyon şefi', 'Section leader');
  String get sectionLeaderHint => _(
    'Bu partinin kayıtlarını önce o dinler, sonra sana gönderir.',
    'They hear this part\'s takes first, then send them on to you.',
  );
  String get changePart => _('Partisi', 'Part');
  String get removeFromChoir => _('Korodan çıkar', 'Remove from choir');
  String removeConfirm(String name) => _(
    '$name korodan çıkarılsın mı? Erişimi hemen kapanır.',
    'Remove $name? Their access ends at once.',
  );
  String get leaveOnline => _('Korodan ayrıl', 'Leave the choir');
  String get leaveConfirm => _(
    'Korodan ayrılırsan yeniden katılmak için yeni bir davet gerekir.',
    'If you leave, you will need a new invite to rejoin.',
  );
  String get deleteChoir => _('Koroyu sil', 'Delete the choir');
  String deleteConfirm(String name) => _(
    '$name ve tüm üyelikleri silinsin mi? Geri alınamaz.',
    'Delete $name and all its memberships? This cannot be undone.',
  );
  String get confirm => _('Evet', 'Yes');
  String get membersTitle => _('Üyeler', 'Members');
  String membersCount(int n) => _('$n kişi', '$n people');
  String get workComesLater => _(
    'Ödevler, repertuvar ve kayıtlar koronun Drive hesabı bağlandığında burada olacak.',
    'Assignments, repertoire and takes arrive here once the choir\'s Drive is connected.',
  );
  String get youLead => _('Partisyon şefisin', 'You lead your part');
  String get retry => _('Yeniden dene', 'Try again');
  String backendProblem(BackendProblem p) => switch (p) {
    BackendProblem.inviteInvalid => _(
      'Kod geçersiz, süresi dolmuş ya da iptal edilmiş.',
      'The code is wrong, expired or revoked.',
    ),
    BackendProblem.alreadyMember => _(
      'Bu koroda zaten varsın.',
      'You are already in this choir.',
    ),
    BackendProblem.alreadyDecided => _(
      'Bu istek zaten yanıtlandı.',
      'This request was already answered.',
    ),
    BackendProblem.notAllowed => _(
      'Bunu yapma yetkin yok.',
      'You are not allowed to do that.',
    ),
    BackendProblem.wrongCode => _(
      'Kod yanlış ya da süresi dolmuş.',
      'The code is wrong or expired.',
    ),
    BackendProblem.conductsChoir => _(
      'Şefi olduğun koro duruyor. Önce koroyu sil, sonra hesabını silebilirsin.',
      'You still conduct a choir. Delete the choir first, then your account.',
    ),
    BackendProblem.assignmentClosed => _(
      'Şef bu ödevi kapatmış. Kaydın telefonunda duruyor.',
      'The conductor closed this assignment. Your take stays on this phone.',
    ),
    BackendProblem.outOfDate => _(
      'Bu sırada başka bir değişiklik oldu. Yenileyip tekrar dene.',
      'Something changed meanwhile. Refresh and try again.',
    ),
    BackendProblem.driveMissing => _(
      'Şef koronun Google Drive hesabını henüz bağlamadı.',
      'Your conductor has not connected the choir\'s Google Drive yet.',
    ),
    BackendProblem.consentRequired => _(
      'Bunun için önce doğum yılın, 18 yaşından küçüksen velinin onayı gerekiyor.',
      'This needs your birth year first and, if you are under 18, a parent\'s confirmation.',
    ),
    BackendProblem.offline => _(
      'Bağlantı yok. İnternetini kontrol edip yeniden dene.',
      'No connection. Check your internet and try again.',
    ),
    BackendProblem.unknown => _(
      'Bir şey ters gitti. Yeniden dene.',
      'Something went wrong. Try again.',
    ),
  };

  // Online choir work (CHOIR-B2/B3)
  String get takeUploaded => _(
    'Kayıt gönderildi. Partindekiler ve partisyon şefin dinleyebilir.',
    'Take sent. Your part and its section leader can hear it.',
  );
  String get sharedWithChoir =>
      _('Koroyla paylaşıldı.', 'Shared with the choir.');
  String get forwardToConductor => _('Şefe gönder', 'Send to conductor');
  String get leaderDecideTitle =>
      _('Bu kayıt ne olsun?', 'What happens to this take?');
  String get leaderQueue => _('Partimin kayıtları', 'My part\'s takes');
  String get partTakesTitle => _('Partimden kayıtlar', 'Takes from my part');
  String get partTakesHint => _(
    'Yalnız partindekiler, partisyon şefin ve (kendisine gönderilince) şef dinler.',
    'Only your part, its section leader and (once sent on) the conductor can hear these.',
  );
  String get forwarded => _('Şefe gönderildi.', 'Sent to the conductor.');
  String get openOnlineWork =>
      _('Ödevler ve kayıtlar', 'Assignments and takes');
  String get openOnlineWorkSub => _(
    'Repertuvar, ödevler, eşlikli kayıt, geri bildirim',
    'Repertoire, assignments, accompanied takes, feedback',
  );
  String get driveTitle =>
      _('Koronun Google Drive\'ı', 'Choir\'s Google Drive');
  String driveConnected(String? email) => email == null
      ? _('Bağlı', 'Connected')
      : _('Bağlı · $email', 'Connected · $email');
  String get driveConnect => _('Drive\'ı bağla', 'Connect Drive');
  String get driveConnectHint => _(
    'Koro adına açtığınız Google hesabıyla giriş yapın. Nota, MIDI ve kayıtlar o hesabın Drive\'ında tutulur.',
    'Sign in with the choir\'s own Google account. Scores, MIDI and takes are kept in its Drive.',
  );
  String get driveWaiting => _(
    'Şef Drive\'ı bağlayınca ödevler ve kayıtlar açılır.',
    'Assignments and takes open once your conductor connects Drive.',
  );
  String get driveCheckAgain =>
      _('Bağladım, kontrol et', 'Connected, check again');

  // Calendar
  String get events => _('Provalar ve konserler', 'Rehearsals and concerts');
  String get eventsSub =>
      _('Takvim ve katılım yanıtları', 'Calendar and who is coming');
  String eventsCount(int n) => n == 0
      ? _('Yaklaşan etkinlik yok', 'Nothing coming up')
      : _('$n yaklaşan etkinlik', n == 1 ? '1 coming up' : '$n coming up');
  String get noEvents => _(
    'Henüz prova ya da konser eklenmedi.',
    'No rehearsal or concert has been added yet.',
  );
  String get noEventsConductor => _(
    'İlk provayı ekle; koristler tarihini görür ve gelip gelmeyeceğini yazar.',
    'Add the first rehearsal; singers see the date and say whether they are coming.',
  );
  String get upcoming => _('Yaklaşan', 'Coming up');
  String get pastEvents => _('Geçmiş', 'Past');
  String get newEvent => _('Yeni etkinlik', 'New event');
  String get editEvent => _('Etkinliği düzenle', 'Edit event');
  String get saveEvent => _('Kaydet', 'Save');
  String eventKind(EventKind k) => switch (k) {
    EventKind.rehearsal => _('Prova', 'Rehearsal'),
    EventKind.concert => _('Konser', 'Concert'),
  };
  String get eventTitle => _('Başlık', 'Title');
  String get eventTitleHint => _('Örn. Salı provası', 'e.g. Tuesday rehearsal');
  String get eventWhen => _('Tarih ve saat', 'Date and time');
  String get chooseWhen => _('Tarih ve saat seç', 'Choose date and time');
  String get eventPlace => _('Yer', 'Place');
  String get eventPlaceHint => _('Salon, adres', 'Hall, address');
  String get eventNote => _('Not', 'Note');
  String get eventNoteHint => _(
    'Çalışılacak eserler, getirilecekler',
    'Pieces to rehearse, what to bring',
  );
  String get needTitleWhen =>
      _('Başlık ve tarih gerekli.', 'A title and a date are needed.');
  String get deleteEvent => _('Etkinliği sil', 'Delete event');
  String get deleteEventBody => _(
    'Etkinlik ve verilen yanıtlar silinir.',
    'The event and its answers are deleted.',
  );

  /// "3 gün sonra", "Bugün", "Yarın".
  String eventIn(DateTime now, DateTime at) {
    final local = at.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final days = day.difference(today).inDays;
    if (days < 0) return _('Geçti', 'Past');
    if (days == 0) return _('Bugün', 'Today');
    if (days == 1) return _('Yarın', 'Tomorrow');
    return _('$days gün sonra', 'In $days days');
  }

  String get areYouComing => _('Geliyor musun?', 'Are you coming?');
  String rsvp(RsvpAnswer a) => switch (a) {
    RsvpAnswer.coming => _('Geliyorum', 'Coming'),
    RsvpAnswer.maybe => _('Belki', 'Maybe'),
    RsvpAnswer.notComing => _('Gelemiyorum', 'Not coming'),
  };
  String get rsvpNoteHint =>
      _('Şefe not (isteğe bağlı)', 'A note for the conductor (optional)');
  String get rsvpNoteSave => _('Notu kaydet', 'Save note');
  String get rsvpSaved => _('Yanıtın kaydedildi.', 'Your answer is saved.');
  String get rsvpLocalOnly => _(
    'Bu koro yalnız bu cihazda; yanıtın şefe gitmez.',
    'This choir lives on this device only; your answer does not reach the conductor.',
  );
  String get rsvpSeenBy => _(
    'Yanıtını yalnız sen ve şef görür.',
    'Only you and the conductor see your answer.',
  );
  String get answers => _('Yanıtlar', 'Answers');
  String get noAnswer => _('Yanıt yok', 'No answer');
  String rsvpSummary(int coming, int maybe, int notComing, int none) => _(
    '$coming geliyor · $maybe belki · $notComing gelemiyor · $none yanıt yok',
    '$coming coming · $maybe maybe · $notComing not coming · $none no answer',
  );

  // Ready for rehearsal
  String stepReached(PartStep s) => _(
    'En son basamak: ${s.index + 1}/${PartStep.values.length} · ${stepName(s)}',
    'Furthest step: ${s.index + 1} of ${PartStep.values.length} · ${stepName(s)}',
  );
  String get readyTitle => _('Provaya hazırım', 'Ready for rehearsal');
  String get readyBody => _(
    'Partini tek başına tutabiliyorsan işaretle. Kendi beyanın; ölçüm değil. Koro görür.',
    'Mark it when you can hold your part alone. It is your own word, not a measurement. The choir sees it.',
  );
  String get readyNeedsLastStep => _(
    'Son basamağı ("Partin yok") çalıştıktan sonra işaretleyebilirsin.',
    'You can mark it after practising the last step ("Part missing").',
  );
  String get readyMarked =>
      _('Hazırım diye işaretledin', 'You marked it ready');
  String readyOf(int ready, int singers) =>
      _('$ready/$singers hazırım dedi', '$ready of $singers said ready');
  String get readySelfReport => _(
    '"Hazırım" koristin kendi beyanıdır; ölçüm değildir.',
    '"Ready" is the singer\'s own word, not a measurement.',
  );

  // Choir mode (STRAT-03 Faz 1): its own bottom bar and home.
  String get modeVoice => _('Ses eğitimi', 'Voice training');
  String get modeVoiceShort => _('Ses', 'Voice');
  String get modeChoir => _('Koro', 'Choir');
  String get modeSwitchLabel =>
      _('Ses eğitimi ile koro arasında geç', 'Switch between voice and choir');
  String get tabHome => _('Koro', 'Choir');
  String get tabWork => _('Ödevler', 'Assignments');
  String get tabCalendar => _('Takvim', 'Calendar');
  String get tabExercises => _('Egzersiz', 'Exercises');
  String get tabListen => _('Dinleme', 'Listening');
  String get tabMembers => _('Üyeler', 'Members');
  String get pickChoir => _('Koro seç', 'Choose a choir');
  String get manageChoirs => _('Koro ekle ya da katıl', 'Add or join a choir');
  String get nextRehearsal => _('Sıradaki prova', 'Next rehearsal');
  String get nextConcert => _('Sıradaki konser', 'Next concert');
  String get thisWeeksWork => _('Bu haftanın ödevi', 'This week\'s work');
  String get queueEmpty => _(
    'Bekleyen kayıt yok. Gönderilen kayıtlar burada sıraya girer.',
    'Nothing waiting. Sent takes queue up here.',
  );
  String get choirEntryTitle =>
      _('Koronla buradan çalış', 'Work with your choir here');
  String get choirEntryBody => _(
    'Şefin bir davet kodu verdiyse onunla katıl. Şefsen koronu kur ve koristleri davet et.',
    'If your conductor gave you an invite code, join with it. If you conduct, set up your choir and invite the singers.',
  );
  String get haveInvite => _('Davet kodum var', 'I have an invite code');

  /// The empty tab's button: it opens a file picker, so it names the file.
  String get openInviteFile => _('Davet dosyasını aç', 'Open the invite file');
  String get setUpChoir => _('Koro kur', 'Set up a choir');
  String get openFromFile => _('Dosyadan aç', 'Open from a file');

  // Singer exercises tab (KORO-EX-01 Faz 1)
  String get exSubtitle => _(
    'Isın, partini hazırla, kulağını ve ritmini çalış.',
    'Warm up, get your part ready, train your ear and rhythm.',
  );
  String get exPrepare => _('Nefes ve ısınma', 'Breath and warm-up');
  String get exVoice => _('Ses kalitesi', 'Voice quality');
  String get exDiction => _('Söz ve artikülasyon', 'Words and articulation');
  String get exPart => _('Partim', 'My part');
  String get exEar => _('Kulak ve akort', 'Ear and tuning');
  String get exRhythm => _('Ritim ve aksak', 'Rhythm and odd metres');
  // KORO-YIL-01 step 3: the "This week" card
  String get weekCaption => _('Bu hafta', 'This week');
  String get weekPick => _('Haftanı seç', 'Pick your week');
  String get weekPickSub => _(
    'Koronun 52 haftalık çalışma programı',
    'The 52-week choir practice programme',
  );
  String get weekPickNote => _(
    'Sezona yeni başladıysan 1. haftayı seç. Hafta her pazartesi ilerler; '
        'istediğinde değiştirirsin. Seçimin yalnız bu telefonda kalır.',
    'New season? Pick week 1. The week moves on every Monday; you can change '
        'it any time. Your pick stays on this phone.',
  );
  String get weekChange => _('Haftayı değiştir', 'Change week');
  String weekNumber(int n) => _('$n. hafta', 'Week $n');
  String weekTitle(ProgramWeek w) => _(w.titleTr, w.titleEn);
  String weekAim(ProgramWeek w) => _(w.aimTr, w.aimEn);

  /// The programme says "Kart:" for the section's own block; here it is
  /// named as its row is.
  String weekTask((String, String) task, String card) => _(
    task.$1.replaceAll('Kart:', '“$card”:'),
    task.$2.replaceAll('Card:', '“$card”:'),
  );
  String? weekDetail(ProgramItem i) =>
      i.detailTr == null ? null : _(i.detailTr!, i.detailEn!);
  String get weekEmpty => _(
    'Bu hafta boş. Dinlen, istersen müzik dinle.',
    'Nothing this week. Rest, and listen to music if you like.',
  );
  String get weekOpener => _('Günlük açılış', 'Daily opener');
  String weekOpenerSub(int minutes) => _(
    '$minutes dk · şarkı söylediğin güne bununla başla',
    '$minutes min · start each singing day with it',
  );
  String get weekFromWork =>
      _('Ödevlerdeki eserinle', 'With the piece in your assignments');
  String get weekLadder => _('Parti merdiveni', 'Part ladder');
  String get weekDuet => _('Düet', 'Duet');
  String get weekSelfDuet => _('Kendinle düet', 'Duet with yourself');
  String get weekRecord => _('Kaydet ve dinle', 'Record and listen');
  String get weekClap => _('Aksak alkışla', 'Clap the odd metre');
  String get exSingleNote => _('Tek ses eşleme', 'Match one note');
  String get exSingleNoteSub => _(
    'Duy, bekle, söyle · mikrofon gerekli, puansız',
    'Hear it, wait, sing it · microphone needed, unscored',
  );
  String get exSyncopation => _('Senkop', 'Syncopation');
  String get exSyncopationSub => _(
    'Kısa–uzun–kısa · dokunarak tekrar et',
    'Short–long–short · tap it back',
  );
  String get exRangeTitle => _('Ses aralığını ölç', 'Measure your range');
  String get exExperimental => _('Deneysel', 'Experimental');
  // Faz 2a: guided blocks, routines, cool-down (no microphone, no score)
  String get exCoolDown =>
      _('Soğuma ve öz kontrol', 'Cool-down and self-check');
  // KORO-REF-01 F1: the sung warm-up
  String get warmUpCaption => _('Isınmaya başla', 'Start warming up');
  String warmUpTitle(int minutes) =>
      _('$minutes dakikalık sesli ısınma', '$minutes-minute sung warm-up');
  String warmUpSub(int steps) => _(
    '$steps adım · piyano çalar, sen söylersin',
    '$steps steps · the piano plays, you sing',
  );
  String get rehearsalWarmUp => _('Prova ısınması', 'Rehearsal warm-up');
  String get rehearsalWarmUpSub => _(
    '10–12 dk · piyano çalar, tonu sen yürütürsün',
    '10–12 min · the piano plays, you move the key',
  );
  String get exRoutines => _('Hazır rutin', 'Ready routines');
  String get exDraft => _('Taslak', 'Draft');
  String get exDraftNote => _(
    'Buradaki çalışmalar ve haftalık program taslak: eğitimci onayı '
        'bekliyor. Sonuçları puan ya da not sayılmaz.',
    'The exercises and the weekly programme here are drafts, waiting for an '
        'educator. Their results are not scores or marks.',
  );
  String blockTitle(GuidedBlock b) => _(b.titleTr, b.titleEn);
  String blockSub(GuidedBlock b) => _(
    '${b.steps.length} adım · ${b.minutes} dk · mikrofonsuz',
    '${b.steps.length} steps · ${b.minutes} min · no microphone',
  );
  String routineTitle(int minutes) =>
      _('$minutes dakikalık rutin', '$minutes-minute routine');
  String routineSub(int items) => _(
    '$items bölüm sırayla · ölçüm yok',
    '$items parts in order · not measured',
  );
  String get exOtherParts => _('Öteki ses grupları', 'Other voice parts');
  String get exOtherPartsSub => _(
    'Başka bir partiyi de söylüyorsan onun çalışması',
    'The exercise of another part, if you sing that too',
  );
  String get exNoPart => _(
    'Partin seçilince partine özel çalışma burada görünür.',
    'Once your part is set, a part-specific block shows here.',
  );
  String get exHealth => _(
    'Ağrı, kısıklık ya da ateş varsa bugün söyleme, dinlen. Kısıklık '
        'geçmiyorsa bir kulak burun boğaz uzmanına görün.',
    'With pain, hoarseness or a fever, do not sing today; rest. If the '
        'hoarseness does not go away, see an ear, nose and throat '
        'specialist.',
  );
  String exRangeSub(String? part, String? range) => switch ((part, range)) {
    (final p?, final r?) => _('$p · son ölçüm: $r', '$p · last measured: $r'),
    (final p?, null) => _(
      '$p · rahat bölgeni bul, mikrofon gerekli',
      '$p · find your comfortable range, microphone needed',
    ),
    (null, final r?) => _('Son ölçüm: $r', 'Last measured: $r'),
    (null, null) => _(
      'Rahat bölgeni bul · mikrofon gerekli',
      'Find your comfortable range · microphone needed',
    ),
  };

  // Range board (STRAT-03 Faz 3.3)
  String get rangeBoard => _('Ses aralığı sıralaması', 'Vocal range board');
  String rangeSortName(RangeSort s) => switch (s) {
    RangeSort.match => _('Eşleşme', 'Match'),
    RangeSort.width => _('Genişlik', 'Width'),
    RangeSort.highest => _('En tiz', 'Highest'),
    RangeSort.lowest => _('En pes', 'Lowest'),
  };
  String get allParts => _('Tüm partiler', 'All parts');
  String get rangeDraft => _(
    'Taslak ölçüm. Eşleşme puanı ulaştığın notaları ne kadar temiz tuttuğunu gösterir; aralık genişliği puana girmez. Ses tipi ya da yetenek belgesi değildir.',
    'Draft measurement. The match score is how cleanly you held the notes you reached; range width is not part of it. Not a voice type or a skill grade.',
  );
  String get rangeShareFirst => _(
    'Diğerlerinin sonuçlarını görmek için önce kendi sonucunu paylaş: aralık testini bitir ve "Koronla paylaş"a dokun.',
    'Share your own result to see the others: finish the range test and tap "Share with your choir".',
  );
  String get rangeEmpty =>
      _('Henüz kimse paylaşmadı.', 'Nobody has shared yet.');
  String get rangeUnshare =>
      _('Sonucumu sıralamadan kaldır', 'Take my result off the board');
  String get rangeDeviceOnly => _(
    'Bu koro yalnız bu cihazda: sonucunu yalnız sen görürsün.',
    'This choir is on this device only: only you see your result.',
  );
  String rangeSemitones(int n) => _('$n yarım ses', '$n semitones');
  String rangeScoreLabel(int score) => _('Eşleşme $score', 'Match $score');
  String get rangeBadges => _('Rozetler', 'Badges');
  String get rangeMedals => _('Koro madalyaları', 'Choir medals');
  String rangeBadgeName(RangeBadge b, ChoirPart part) => switch (b) {
    RangeBadge.cleanest => _(
      'En temiz eşleşme · ${partName(part)}',
      'Cleanest match · ${partName(part)}',
    ),
    RangeBadge.widest => _(
      'En geniş aralık · ${partName(part)}',
      'Widest range · ${partName(part)}',
    ),
    RangeBadge.highest => _(
      'En tiz ${partName(part).toLowerCase()}',
      'Highest ${partName(part).toLowerCase()}',
    ),
    RangeBadge.lowest => _(
      'En pes ${partName(part).toLowerCase()}',
      'Lowest ${partName(part).toLowerCase()}',
    ),
  };
  String get rangeShareTitle => _('Koronla paylaş', 'Share with your choir');
  String get rangeShareBody => _(
    'Sonucun yalnız seçtiğin koroya gider; şef ve sonucunu paylaşan koristler görür. İstediğin zaman kaldırabilirsin. Rahat ettiğin yerde durman, daha yüksek sıradan önemlidir.',
    'Your result goes only to the choir you pick; the conductor and singers who shared theirs see it. You can take it off any time. Stopping where it is comfortable matters more than a higher place.',
  );
  String get rangeShared => _('Paylaşıldı', 'Shared');
  String rangeStanding(
    int inPart,
    int partSize,
    int inChoir,
    int choirSize,
  ) => _(
    'Partinde $inPart. / $partSize · koroda $inChoir. / $choirSize',
    'In your part $inPart of $partSize · in the choir $inChoir of $choirSize',
  );

  // Festival guide (STRAT-03 Faz 6)
  String get festivals => _('Festivaller', 'Festivals');
  String get festivalsNote => _(
    'Özet ve bağlantıdır; koşulları resmî sayfa belirler. Başvurmadan önce resmî sayfayı aç.',
    'A summary and a link; the official page sets the terms. Open it before you apply.',
  );
  String festivalRegion(FestivalRegion? r) => switch (r) {
    null => _('Tümü', 'All'),
    FestivalRegion.turkey => _('Türkiye', 'Türkiye'),
    FestivalRegion.europe => _('Avrupa', 'Europe'),
    FestivalRegion.northAmerica => _('Kuzey Amerika', 'North America'),
    FestivalRegion.asia => _('Asya', 'Asia'),
    FestivalRegion.other => _('Diğer', 'Other'),
  };
  String festivalKind(FestivalKind k) => switch (k) {
    FestivalKind.festival => _('Festival', 'Festival'),
    FestivalKind.competition => _('Yarışma', 'Competition'),
  };
  String applyDaysLeft(int days) => days == 0
      ? _('Başvuru bugün bitiyor', 'Applications close today')
      : _(
          'Başvuruya $days gün',
          days == 1 ? '1 day to apply' : '$days days to apply',
        );
  String get applyClosed => _('Başvuru kapalı', 'Applications closed');
  String get applyUnknown =>
      _('Başvuru tarihi açıklanmadı', 'Application date not announced');
  String applyBy(String date) => _('Son başvuru $date', 'Apply by $date');
  String earlyBy(String date) => _('Erken kayıt $date', 'Early bird $date');
  String checked(String date, FestivalCheck c) => switch (c) {
    FestivalCheck.official => _(
      'Son kontrol $date · resmî sayfadan',
      'Last checked $date · on the official page',
    ),
    FestivalCheck.webSearch => _(
      'Son kontrol $date · arama sonuçlarından, resmî sayfada doğrulanmadı',
      'Last checked $date · from search results, not confirmed on the official page',
    ),
  };
  String get festivalStale => _(
    'Bu bilgi 90 günden eski; güncel olmayabilir.',
    'This is over 90 days old and may be out of date.',
  );
  String get openOfficial => _('Resmî sayfayı aç', 'Open the official page');
  String get noFestivals =>
      _('Bu bölgede kayıt yok.', 'Nothing listed for this region.');

  // Weekly league (STRAT-03 Faz 5a)
  String get league => _('Haftalık koro ligi', 'Weekly choir league');
  String get leagueOff => _(
    'Şef ligi henüz açmadı.',
    'Your conductor has not switched the league on.',
  );
  String get leagueSwitch => _('Ligi aç', 'League on');
  String leagueGoal(int n) =>
      _('Haftalık hedef: $n çalışma günü', 'Weekly goal: $n practice days');
  String get leagueNote => _(
    'Çalışma günlerini sayar: o gün en az bir egzersiz cevapladın mı. Ses kalitesi ya da yetenek ölçmez. Şef her raporu görür; korist diğerlerini kendi haftasını paylaşınca görür.',
    'It counts practice days: did you answer at least one exercise that day. Not voice quality or skill. The conductor sees every report; a singer sees the others after sharing their own week.',
  );
  String get partLeague => _('Partiler arası lig', 'Part league');
  String partLine(double avg, int n) => _(
    'Ortalama ${avg.toStringAsFixed(1)} gün · $n kişi',
    'Average ${avg.toStringAsFixed(1)} days · $n singers',
  );
  String get weekBestTitle =>
      _('Haftanın en düzenlileri', 'This week\'s most regular');
  String weekBestOf(ChoirPart p) => switch (p) {
    ChoirPart.soprano => _('Haftanın sopranosu', 'Soprano of the week'),
    ChoirPart.alto => _('Haftanın altosu', 'Alto of the week'),
    ChoirPart.tenor => _('Haftanın tenoru', 'Tenor of the week'),
    ChoirPart.bass => _('Haftanın bası', 'Bass of the week'),
  };
  String get weekBestRule => _(
    'En çok çalışma günü; eşitlikte ilk deneme dinleme doğruluğu. Partide en az iki kişi gerekir.',
    'Most practice days; ties go to first-try listening accuracy. A part needs at least two singers.',
  );
  String myWeekLine(int days, int? accuracy) => accuracy == null
      ? _('Bu hafta $days gün çalıştın', 'You practised $days days this week')
      : _(
          'Bu hafta $days gün çalıştın · ilk deneme doğruluğu $accuracy/100',
          'You practised $days days this week · first-try accuracy $accuracy/100',
        );
  String get shareWeek =>
      _('Haftamı koroyla paylaş', 'Share my week with the choir');
  String get weekShared => _('Haftan paylaşıldı', 'Your week is shared');
  String get leaveLeagueLink =>
      _('Ligden çık ve raporlarımı sil', 'Leave and delete my reports');
  String get noReports =>
      _('Bu hafta henüz rapor yok.', 'No reports this week yet.');

  String get remindDeadline =>
      _('Son tarihi hatırlat', 'Remind me of the deadline');
  String get reminderOn => _(
    'Hatırlatma açık · 30, 7 ve 1 gün önce',
    'Reminder on · 30, 7 and 1 days before',
  );
  // Freshness of an online choir (KORO-REF-01 F0)

  String syncedAt(String? time) => time == null
      ? _('Henüz yenilenmedi', 'Not updated yet')
      : _('Son yenileme: $time', 'Last updated: $time');
  String syncFailed(String? time) => time == null
      ? _('Yenilenemedi.', 'Could not update.')
      : _('Yenilenemedi. Son bilgi: $time', 'Could not update. Showing: $time');
  String get syncNow => _('Yenile', 'Update');
  String get syncing => _('Yenileniyor…', 'Updating…');

  // Changing an assignment (KORO-REF-01 F0)

  String get editAssignment => _('Ödevi düzenle', 'Edit assignment');
  String get saveChanges => _('Değişiklikleri kaydet', 'Save changes');
  String get editPiece => _('Eseri düzenle', 'Edit piece');
  String get savePieceChanges => _('Eseri kaydet', 'Save piece');
  String get closeAssignment => _('Ödevi kapat', 'Close assignment');
  String get closeAssignmentBody => _(
    'Koristler artık kayıt gönderemez. Gelen kayıtlar ve notların durur. '
        'İstediğinde yeniden açabilirsin.',
    'Singers can no longer send takes. Takes and your notes stay. You can '
        'open it again any time.',
  );
  String get reopenAssignment => _('Yeniden aç', 'Open again');
  String get deleteAssignment => _('Ödevi sil', 'Delete assignment');
  String get deleteAssignmentBody => _(
    'Henüz kayıt gelmedi. Ödev herkesten silinir; koristlerin göndermediği '
        'taslak kayıtlar artık gönderilemez.',
    'No takes have arrived. It is deleted for everyone; takes singers have '
        'not sent yet can no longer be sent.',
  );
  String get closedTag => _('Kapalı', 'Closed');
  String get closedWork => _('Kapanan ödevler', 'Closed assignments');
  String get closedForSinger => _(
    'Şef bu ödevi kapattı. Yeni kayıt gönderilemez.',
    'The conductor closed this assignment. No new takes can be sent.',
  );
  String get assignmentGone => _(
    'Bu ödev artık yok. Şef silmiş olabilir.',
    'This assignment is no longer here. The conductor may have deleted it.',
  );
  String get pieceLocked => _(
    'Bu esere kayıt geldi. Yalnız adı ve ses dizilişi değişir. Başka ölçüler '
        'ya da başka bir dosya için yeni eser ekle.',
    'This piece has takes. Only its title and voicing can change. For other '
        'measures or another file, add a new piece.',
  );
  String get hasTakesTag => _('kayıt geldi', 'has takes');
  String editProblem(AssignmentEditProblem p) => switch (p) {
    AssignmentEditProblem.passage => _(
      'Kayıt gelen eserin ölçüleri ya da dosyası değiştirilemez. Yeni eser '
          'ekle.',
      'A piece with takes keeps its measures and file. Add a new piece.',
    ),
    AssignmentEditProblem.removed => _(
      'Kayıt gelen eser ya da ses grubu çıkarılamaz. Ödevi kapatabilirsin.',
      'A piece or part with takes cannot be removed. You can close the '
          'assignment.',
    ),
    AssignmentEditProblem.shorter => _(
      'Kayıt geldikten sonra süre kısaltılamaz.',
      'The time limit cannot be cut once takes arrive.',
    ),
    AssignmentEditProblem.hasTakes => _(
      'Bu ödeve kayıt gelmiş. Silmek yerine kapat.',
      'This assignment has takes. Close it instead.',
    ),
    AssignmentEditProblem.gone => assignmentGone,
  };
  String get dueInPast => _(
    'Son gönderim zamanı ileride olmalı.',
    'The due time must be in the future.',
  );
  String get noDueChosen => _('Son tarihi kaldır', 'Remove the due date');
  String get reuseMidi => _('Yüklediklerinden seç', 'Pick one you uploaded');
  String get reuseMidiTitle => _('Yüklü MIDI dosyaları', 'Uploaded MIDI files');
  String get reusedMap =>
      _('Ses grupları bu dosyadan geliyor', 'Parts come with this file');
  String get strayDrafts => _('Gönderilemeyen kayıtların', 'Unsendable takes');
  String get strayDraftsHint => _(
    'Şef bu kayıtların ödevini değiştirdi ya da sildi. Dinleyip silebilirsin.',
    'The conductor changed or deleted their assignment. You can listen and '
        'delete them.',
  );
  String get strayDeleteBody => _(
    'Kayıt bu telefondan kalıcı olarak silinir.',
    'The take is deleted from this phone for good.',
  );
  String get more => _('Diğer', 'More');
  String get moreSub => _(
    'Ses aralığı, haftalık lig, festivaller',
    'Voice range, weekly league, festivals',
  );

  String get reminderNeedsNotifications => _(
    'Bildirimler Ayarlar\'da açıksa gelir.',
    'Arrives if notifications are on in Settings.',
  );
}
