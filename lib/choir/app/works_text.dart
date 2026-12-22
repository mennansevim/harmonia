import '../../domain/lang.dart';
import 'choir_text.dart';

/// Words of the repertoire and the hard-spot loop (KORO-REF-01 F2).
extension WorksText on CT {
  String _(String tr, String english) =>
      en ? translateEnglish(english, language) : tr;

  String get works => _('Eserler', 'Works');
  String worksCount(int n) => n == 0
      ? _('Henüz eser yok', 'No works yet')
      : _('$n eser', n == 1 ? '1 work' : '$n works');
  String get worksEmpty => _(
    'Eserin notası, MIDI dosyası, kayıtları ve ödevleri burada bir arada durur.',
    'A work keeps its scores, MIDI, recordings and assignments together.',
  );
  String get newWork => _('Yeni eser', 'New work');
  String get editWork => _('Eseri düzenle', 'Edit work');
  String get workTitleField => _('Eserin adı', 'Title');
  String get composer => _('Besteci (isteğe bağlı)', 'Composer (optional)');
  String workFolderNote(String folder) => _(
    'Drive klasörü "$folder" olarak kalır.',
    'Its Drive folder stays "$folder".',
  );
  String workUse(int assignments) => assignments == 0
      ? _('ödevi yok', 'no assignments')
      : _(
          '$assignments ödev',
          assignments == 1 ? '1 assignment' : '$assignments assignments',
        );
  String get workMidi => _('MIDI', 'MIDI');
  String get workMidiEmpty => _(
    'Henüz MIDI yok. Bu eserle ödev verirken yüklersen burada da görünür.',
    'No MIDI yet. One you add with an assignment of this work shows here.',
  );
  String get workMidiHint =>
      _('Baştan sona çalış', 'Practise from start to end');
  String get workFiles => _('Nota ve kayıtlar', 'Scores and recordings');
  String get workFilesEmpty =>
      _('Bağlı nota ya da kayıt yok.', 'No scores or recordings linked.');
  String get addWorkFile => _('Yeni kaynak ekle', 'Add a new item');
  String get linkWorkFiles => _('Kaynaklardan bağla', 'Link from the library');
  String get linkWorkMidi =>
      _('Yüklü MIDI\'den bağla', 'Link an uploaded MIDI');
  String get linkDone => _('Tamam', 'Done');
  String get workAssignments => _('Ödevler', 'Assignments');
  String get workAssignmentsEmpty =>
      _('Bu eserle ödev verilmedi.', 'No assignment uses this work.');
  String get deleteWork => _('Eseri sil', 'Delete work');
  String get deleteWorkBody => _(
    'Eser kaydı koroda silinir. Dosyaları Kaynaklar\'da ve Drive\'da kalır.',
    'The work is removed for the choir. Its files stay in the library and in '
        'Drive.',
  );
  String get workGone =>
      _('Bu eser artık yok.', 'This work is no longer there.');

  // From old assignments
  String worksFound(int n) =>
      _('$n eser bulundu', n == 1 ? '1 work found' : '$n works found');
  String get worksFoundSub => _(
    'Ödevlerindeki adlardan. Kontrol edip onayla.',
    'From the names in your assignments. Check and confirm.',
  );
  String get suggestionsBody => _(
    'Aynı eser iki adla yazılmışsa birleştir, farklı eserler bir araya '
        'gelmişse ayır. Onaylamadan hiçbir şey değişmez; kayıtlar, geri '
        'bildirimler ve "hazırım" işaretleri aynı kalır.',
    'Merge a work written under two names, split different works that ended '
        'up together. Nothing changes until you confirm; takes, feedback and '
        '"ready" marks stay.',
  );
  String saveWorks(int n) => n == 0
      ? _('Eser seç', 'Choose works')
      : _('$n eseri kaydet', n == 1 ? 'Save 1 work' : 'Save $n works');
  String groupUse(int pieces) => _(
    '$pieces ödev parçası',
    pieces == 1 ? '1 assigned piece' : '$pieces assigned pieces',
  );
  String get joinsWork => _('kayıtlı esere eklenir', 'joins the work you have');
  String get groupPieces => _('Bu eserin geçtiği yerler', 'Where it is used');
  String get splitOff => _('Ayır', 'Split off');
  String get mergeWith => _('Başka adla birleştir', 'Merge with another name');
  String get worksSaved => _('Eserler kaydedildi.', 'Works saved.');
  String get worksSavedDevice => _(
    'Eserler kaydedildi. Koristlere gitmesi için koro paketini paylaş.',
    'Works saved. Share the choir package so singers get them.',
  );

  // In the piece editor
  String get chooseWork => _('Eserlerden seç', 'Choose a work');
  String get chooseWorkSub => _(
    'Adı, ses dizilişi ve MIDI dosyası birlikte gelir',
    'Brings its title, scoring and MIDI file',
  );
  String get clearWork => _('Eser bağını kaldır', 'Unlink the work');

  // Hard spot
  String get hardSpot => _('Zor yer', 'Hard spot');
  String get hardSpotBody => _(
    'Takıldığın 2–4 ölçüyü döngüye al. Bölümün geri kalanı çalmaz.',
    'Loop the 2–4 bars you slip on. The rest of the passage stays silent.',
  );
  String hardSpotRange(int from, int to) =>
      _('Ölçü $from–$to', 'Bars $from–$to');
  String get hardSpotCountIn => _(
    'Her turdan önce bir ölçü sayılır.',
    'One bar is counted in before each round.',
  );
  String get hardSpotNoStep => _(
    'Buradaki çalışma bölümün basamağını ilerletmez.',
    'Work here does not move the step of the whole passage.',
  );
  String barsLong(int n) => _('$n ölçü', '$n bars');
  String get earlier => _('Bir ölçü geri', 'One bar earlier');
  String get later => _('Bir ölçü ileri', 'One bar later');
  String get startBar => _('Başlangıç ölçüsü', 'First bar');
}
