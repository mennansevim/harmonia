// Üretilen dosya: design-exports/koro-yillik-program-2026-12-22/
// build_program.py. Elle düzenlenmez.
part of 'year_program.dart';

const _weeks = <ProgramWeek>[
  ProgramWeek(
    1,
    titleTr: 'Sezon açılışı',
    titleEn: 'Season opening',
    aimTr: 'Nereden başladığını gör, ses grubunu şefle netleştir.',
    aimEn: 'Find your starting point and settle your part with your conductor.',
    singing: true,
    items: [
      ProgramItem('body'),
      ProgramItem('lib_warmup'),
      ProgramItem('cooldown'),
      ProgramItem('single_note'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('koro_rhythm_echo'),
      ProgramItem('range'),
    ],
  ),
  ProgramWeek(
    2,
    titleTr: 'Sezon açılışı',
    titleEn: 'Season opening',
    aimTr: 'Nereden başladığını gör, ses grubunu şefle netleştir.',
    aimEn: 'Find your starting point and settle your part with your conductor.',
    singing: true,
    items: [
      ProgramItem('body'),
      ProgramItem('lib_breath'),
      ProgramItem('lib_warmup'),
      ProgramItem('koro_clap'),
      ProgramItem('part'),
    ],
  ),
  ProgramWeek(
    3,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('vowel-set', 'U, O', 'U, O'),
      ProgramItem('koro_rhythm_echo'),
      ProgramItem('work_ladder', '1. eser: dinle', 'piece 1: listen'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'En tiz yerini işaretle. Kart: beş ünlü, tek nota.',
        'Mark your highest spot. Card: five vowels, one note.',
      ),
      ChoirPart.alto: (
        'Başka partiyle bitişik notalarda olduğun yerleri işaretle. Kart: inen beşli.',
        'Mark where you sit next to another part\'s note. Card: falling five.',
      ),
      ChoirPart.tenor: (
        'En tiz girişini işaretle. Kart: hafif tiz nota.',
        'Mark your highest entry. Card: light high note.',
      ),
      ChoirPart.bass: (
        'Her cümlenin son notasını işaretle. Kart: inen beşli.',
        'Mark the last note of every phrase. Card: falling five.',
      ),
    },
  ),
  ProgramWeek(
    4,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('siren'),
      ProgramItem('vowel-set', 'A, İ', 'A, I'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('pulse_count', '60', '60'),
      ProgramItem('work_ladder', '1. eser: önde', 'piece 1: in front'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'En tiz yeri “u” ile, konuşma sesin kadar hafif söyle.',
        'Sing your highest spot on “oo”, as lightly as you speak.',
      ),
      ChoirPart.alto: (
        'Kart: siren. Ardından partinin en tiz yerini “u” ile söyle.',
        'Card: siren. Then sing the highest spot of your part on “oo”.',
      ),
      ChoirPart.tenor: (
        'Kart: yavaşça aşağı. Tiz girişi aynı hafiflikle başlat.',
        'Card: slowly down. Start the high entry just as lightly.',
      ),
      ChoirPart.bass: (
        'Kart: sayarak söyle. İlk sekiz ölçüyü sayılarla söyle.',
        'Card: sing the counts. Sing the first eight bars on numbers.',
      ),
    },
  ),
  ProgramWeek(
    5,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('vowel-set', 'E', 'E'),
      ProgramItem('koro_voices'),
      ProgramItem('koro_rhythm_dictation'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Zor yer: tize atlama. Önce üst notayı, sonra atlamayı söyle.',
        'Hard spot: a leap up. Sing the top note first, then the leap.',
      ),
      ChoirPart.alto: (
        'Zor yer: aynı notada uzun kaldığın bölüm. Perdeyi düşürme.',
        'Hard spot: where you stay on one note. Do not let it sink.',
      ),
      ChoirPart.tenor: (
        'Zor yer: tize çıkan bölüm. Sondan başa kur.',
        'Hard spot: the climb. Build it from the end.',
      ),
      ChoirPart.bass: (
        'Zor yer: en pes cümle. Küçük sesle, ağzın açık.',
        'Hard spot: the lowest phrase. Small voice, open mouth.',
      ),
    },
  ),
  ProgramWeek(
    6,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('pulse_attack'),
      ProgramItem('text-rhythm'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('koro_clap'),
      ProgramItem('work_ladder', '1. eser: birlikte', 'piece 1: together'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Tiz notalardaki sözlerin yalnız ünlülerini söyle.',
        'Sing only the vowels of the words on your high notes.',
      ),
      ChoirPart.alto: (
        'Sopranodan farklı ritimli sözleri konuşarak çalış.',
        'Speak the words whose rhythm differs from the sopranos.',
      ),
      ChoirPart.tenor: (
        'Tiz girişin sözünü önce rahat bir notada söyle.',
        'Sing the words of the high entry on an easy note first.',
      ),
      ChoirPart.bass: (
        'Aynı cümleyi önce sayarak, sonra sözle söyle.',
        'Sing the same phrase on numbers, then on the words.',
      ),
    },
  ),
  ProgramWeek(
    7,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('breath-marks'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('entry', 'sustan sonra', 'after a rest'),
      ProgramItem('work_ladder', '1. eser: taşı', 'piece 1: carry'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Uzun tiz cümleden önceki nefes yerini belirle.',
        'Choose the breath before your long high phrase.',
      ),
      ChoirPart.alto: (
        'Her girişinden önce duyduğun sesi bul, oradan gir.',
        'Find the sound you hear before each entry and enter from it.',
      ),
      ChoirPart.tenor: (
        'Tiz girişten önce sessiz nefes al, çeneni kaldırma.',
        'Breathe quietly before the high entry; keep your chin down.',
      ),
      ChoirPart.bass: (
        'Suslarda vuruşu içinden say, tam vuruşta gir.',
        'Count inside through the rests and enter right on the beat.',
      ),
    },
  ),
  ProgramWeek(
    8,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('palate'),
      ProgramItem('twister'),
      ProgramItem('koro_voices'),
      ProgramItem('aksak-step', '5/8, 2+3', '5/8, 2+3'),
      ProgramItem('work_duet'),
      ProgramItem('work_ladder', '1. eser: yalnız', 'piece 1: alone'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Düet: basla. Dıştaki iki sesi birlikte duy.',
        'Duet: with the bass. Hear the two outer voices together.',
      ),
      ChoirPart.alto: (
        'Düet: önce basla, sonra tenorla.',
        'Duet: with the bass, then the tenor.',
      ),
      ChoirPart.tenor: (
        'Düet: önce basla, sonra altoyla.',
        'Duet: with the bass, then the alto.',
      ),
      ChoirPart.bass: (
        'Düet: sopranoyla. Cümleleri birlikte bitir.',
        'Duet: with the soprano. End the phrases together.',
      ),
    },
  ),
  ProgramWeek(
    9,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('final-consonant'),
      ProgramItem('siren'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('aksak-speak', '5/8', '5/8'),
      ProgramItem('clap_draft-aksak-5-8', '5/8', '5/8'),
      ProgramItem('work_record', '1. eser', 'piece 1'),
      ProgramItem(
        'work_ladder',
        '2. eser: dinle, önde',
        'piece 2: listen, in front',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Kart: biraz daha tizde. Zorlanırsan geri in.',
        'Card: a little higher. Come back down if it is hard.',
      ),
      ChoirPart.alto: (
        'Kart: partindeki en tiz yer (2. eser).',
        'Card: the highest spot in your part (piece 2).',
      ),
      ChoirPart.tenor: (
        'Kart: partinde dene (2. eser).',
        'Card: try it in your part (piece 2).',
      ),
      ChoirPart.bass: (
        'Kart: küçük ve açık (2. eserin en pes yeri).',
        'Card: small and open (the lowest spot of piece 2).',
      ),
    },
  ),
  ProgramWeek(
    10,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('breath-marks'),
      ProgramItem('missed-letter'),
      ProgramItem('koro_wrong_note'),
      ProgramItem(
        'aksak-part',
        '5/8, eserde varsa',
        '5/8, if your piece has it',
      ),
      ProgramItem(
        'work_ladder',
        '2. eser: birlikte, taşı',
        'piece 2: together, carry',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Ezgi başka partiye geçince sesini küçült.',
        'Sing smaller when the tune moves to another part.',
      ),
      ChoirPart.alto: (
        'Ezgi sana geçince öne çık, sonra geri çekil.',
        'Step forward when you have the tune, then step back.',
      ),
      ChoirPart.tenor: (
        'Altoyla kesiştiğin yerleri yavaş söyle.',
        'Sing slowly where you cross the alto.',
      ),
      ChoirPart.bass: (
        'Atlamalı yerleri önce “u” ile, bağlı söyle.',
        'Sing the leaps on “oo” first, joined.',
      ),
    },
  ),
  ProgramWeek(
    11,
    titleTr: 'Birinci döngü: temel',
    titleEn: 'First cycle: basics',
    aimTr:
        'Sağlam ses açma sırası, düzenli vuruş, partini tek başına tutma. İki kısa eser.',
    aimEn:
        'A steady warm-up, a steady beat and holding your part alone. Two short pieces.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('final-consonant'),
      ProgramItem('pulse_inner', '72', '72'),
      ProgramItem(
        'work_ladder',
        'bütün program: yalnız',
        'whole programme: alone',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Programın en tiz üç yerini hafif sesle, art arda söyle.',
        'Sing the three highest spots of the programme lightly in a row.',
      ),
      ChoirPart.alto: (
        'Programdaki bütün girişlerini sırayla söyle.',
        'Sing all your entries of the programme in order.',
      ),
      ChoirPart.tenor: (
        'Programdaki bütün tiz girişleri hafif başlat.',
        'Start every high entry of the programme lightly.',
      ),
      ChoirPart.bass: (
        'Her eserin ilk ve son notanı duymadan bulmayı dene.',
        'Try to find your first and last note of each piece without hearing it.',
      ),
    },
  ),
  ProgramWeek(
    12,
    titleTr: 'Birinci konser',
    titleEn: 'First concert',
    aimTr: 'Yeni beceri yok. Ses yükü düşer.',
    aimEn: 'No new skills. Your voice works less.',
    singing: true,
    items: [
      ProgramItem('body'),
      ProgramItem('straw'),
      ProgramItem('cooldown'),
      ProgramItem(
        'work_ladder',
        'program: yalnız, günde bir kez',
        'programme: alone, once a day',
      ),
    ],
  ),
  ProgramWeek(
    13,
    titleTr: 'Birinci konser',
    titleEn: 'First concert',
    aimTr: 'Yeni beceri yok. Ses yükü düşer.',
    aimEn: 'No new skills. Your voice works less.',
    singing: true,
    items: [ProgramItem('straw'), ProgramItem('cooldown')],
  ),
  ProgramWeek(
    14,
    titleTr: 'Dinlenme ve tekrar',
    titleEn: 'Rest and review',
    aimTr: 'Ses dinlenir, öğrenilen unutulmaz.',
    aimEn: 'Rest your voice and keep what you learned.',
    singing: true,
    items: [
      ProgramItem('cooldown'),
      ProgramItem(
        'work_record',
        'yalnız konser kaydını dinle',
        'only listen to the concert recording',
      ),
    ],
  ),
  ProgramWeek(
    15,
    titleTr: 'Dinlenme ve tekrar',
    titleEn: 'Rest and review',
    aimTr: 'Ses dinlenir, öğrenilen unutulmaz.',
    aimEn: 'Rest your voice and keep what you learned.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('siren'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('koro_rhythm_echo'),
    ],
  ),
  ProgramWeek(
    16,
    titleTr: 'Ara değerlendirme',
    titleEn: 'Mid-year check',
    aimTr: 'Başlangıç kontrolünü yinele, yeni programa geç.',
    aimEn: 'Repeat the opening check, then start the new programme.',
    singing: true,
    items: [
      ProgramItem('body'),
      ProgramItem('straw'),
      ProgramItem('lib_warmup'),
      ProgramItem('single_note'),
      ProgramItem('koro_rhythm_echo'),
      ProgramItem('clap_draft-aksak-5-8', '5/8', '5/8'),
      ProgramItem('range'),
    ],
  ),
  ProgramWeek(
    17,
    titleTr: 'Ara değerlendirme',
    titleEn: 'Mid-year check',
    aimTr: 'Başlangıç kontrolünü yinele, yeni programa geç.',
    aimEn: 'Repeat the opening check, then start the new programme.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('siren'),
      ProgramItem('koro_clap'),
      ProgramItem('work_ladder', '3. eser: dinle', 'piece 3: listen'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'En uzun tiz notaları işaretle. Kart: inen beşli.',
        'Mark your longest high notes. Card: falling five.',
      ),
      ChoirPart.alto: (
        'Ezginin sana geçtiği yerleri işaretle. Kart: siren.',
        'Mark where the tune comes to you. Card: siren.',
      ),
      ChoirPart.tenor: (
        'Kırılma olabilecek yerleri işaretle. Kart: hafif tiz nota.',
        'Mark where your voice may break. Card: light high note.',
      ),
      ChoirPart.bass: (
        'Uzun tuttuğun notaları işaretle. Kart: inen beşli.',
        'Mark your long notes. Card: falling five.',
      ),
    },
  ),
  ProgramWeek(
    18,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('nasal'),
      ProgramItem('vowels'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('koro_rhythm_dictation'),
      ProgramItem('work_ladder', '3. eser: önde', 'piece 3: in front'),
    ],
  ),
  ProgramWeek(
    19,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('vowels'),
      ProgramItem('twister'),
      ProgramItem('koro_voices'),
      ProgramItem('aksak-step', '7/8, 2+2+3', '7/8, 2+2+3'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Aynı tiz notayı “a” ve “i” ile, aynı renkte söyle.',
        'Sing the same high note on “ah” and “ee” in one colour.',
      ),
      ChoirPart.alto: (
        'Zor yer: yarım ses adımları. Yavaş ve bağlı.',
        'Hard spot: semitone steps. Slow and joined.',
      ),
      ChoirPart.tenor: (
        'Zor yer: tizden inen bölüm. Hafif başla, inerken doldur.',
        'Hard spot: the way down. Start light, fill out as you go.',
      ),
      ChoirPart.bass: (
        'Partini sayarak söyle; ölçü başlarını hafifçe belirt.',
        'Sing your part on numbers; lean a little on the first beats.',
      ),
    },
  ),
  ProgramWeek(
    20,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('consonant-first'),
      ProgramItem('koro_wrong_note'),
      ProgramItem('aksak-speak', '7/8, 2+2+3', '7/8, 2+2+3'),
      ProgramItem('clap_draft-aksak-7-8', '7/8, 2+2+3', '7/8, 2+2+3'),
      ProgramItem('work_ladder', '3. eser: birlikte', 'piece 3: together'),
      ProgramItem('work_duet'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Düet: basla. Son akorları tut ve dinle.',
        'Duet: with the bass. Hold the last chords and listen.',
      ),
      ChoirPart.alto: (
        'Düet: tenorla. İkinizin arasındaki uzaklığı koru.',
        'Duet: with the tenor. Keep the distance between you.',
      ),
      ChoirPart.tenor: (
        'Düet: altoyla. Kendi sözünde kal.',
        'Duet: with the alto. Stay with your own words.',
      ),
      ChoirPart.bass: (
        'Düet: sopranoyla. Ölçü başlarını sağlam ver.',
        'Duet: with the soprano. Give firm first beats.',
      ),
    },
  ),
  ProgramWeek(
    21,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('consonant-first'),
      ProgramItem('aksak-step', '7/8, 3+2+2', '7/8, 3+2+2'),
      ProgramItem('work_ladder', '3. eser: taşı', 'piece 3: carry'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Geniş atlamada ağzını üst nota için önceden hazırla.',
        'Before a wide leap, shape your mouth for the top note.',
      ),
      ChoirPart.alto: (
        'Dörtlü ve beşli atlamaları tek tek, sonra cümlede söyle.',
        'Sing fourths and fifths alone, then in the phrase.',
      ),
      ChoirPart.tenor: (
        'Tize atlarken üst notayı alttakinden hafif söyle.',
        'When you leap up, sing the top note lighter than the lower one.',
      ),
      ChoirPart.bass: (
        'Oktav ve beşli inişlerde alt notaya basma.',
        'Do not press the low note on falls of a fifth or octave.',
      ),
    },
  ),
  ProgramWeek(
    22,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('staccato'),
      ProgramItem('final-consonant'),
      ProgramItem('aksak-speak', '7/8, 3+2+2', '7/8, 3+2+2'),
      ProgramItem('clap_draft-aksak-7-8-b', '7/8, 3+2+2', '7/8, 3+2+2'),
      ProgramItem('work_ladder', '3. eser: yalnız', 'piece 3: alone'),
      ProgramItem('work_record'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Uzun notada vibratoyu 2 saniye daralt, sonra bırak.',
        'Narrow your vibrato for 2 seconds on a long note, then let go.',
      ),
      ChoirPart.alto: (
        'Bir bölümü eşliksiz söyle, sonda ilk notanı yeniden bul.',
        'Sing a section unaccompanied and find your first note again.',
      ),
      ChoirPart.tenor: (
        'Tiz bölümü eşliksiz söyle, kayıtla karşılaştır.',
        'Sing the high section unaccompanied and compare with the recording.',
      ),
      ChoirPart.bass: (
        'Cümle sonlarını eşliksiz tut; perde düşüyor mu dinle.',
        'Hold the phrase ends unaccompanied; listen for sinking.',
      ),
    },
  ),
  ProgramWeek(
    23,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('passage', 'inerek', 'going down'),
      ProgramItem('cooldown'),
      ProgramItem('koro_melody_echo'),
      ProgramItem(
        'work_ladder',
        '4. eser: dinle, önde',
        'piece 4: listen, in front',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Sesinin değiştiği notaları “u” ile yumuşat.',
        'Soften the notes where your voice changes with “oo”.',
      ),
      ChoirPart.alto: (
        'Sesinin değiştiği yeri işaretle, orada sesi küçült.',
        'Mark where your voice changes and sing smaller there.',
      ),
      ChoirPart.tenor: (
        'Kırıldığın notayı işaretle; bir üstünden hafifçe in.',
        'Mark the note where you break; come down lightly from above it.',
      ),
      ChoirPart.bass: (
        'Tize çıkan yerlerde bağırma; “o” ile söyle.',
        'Do not shout where you go high; sing on “oh”.',
      ),
    },
  ),
  ProgramWeek(
    24,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('passage', 'çıkarak', 'going up'),
      ProgramItem('turkish-sounds', 'ğ, ı', 'ğ, ı'),
      ProgramItem('syncopation'),
      ProgramItem('cutoff'),
      ProgramItem('work_self_duet'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Kendinle düet: ikinci ses olarak altoyu söyle.',
        'Duet with yourself: sing the alto as the second voice.',
      ),
      ChoirPart.alto: (
        'Kendinle düet: ikinci ses olarak sopranonun rahat bir yerini söyle.',
        'Duet with yourself: add an easy bit of the soprano.',
      ),
      ChoirPart.tenor: (
        'Kendinle düet: ikinci ses olarak basın rahat bir yerini söyle.',
        'Duet with yourself: add an easy bit of the bass.',
      ),
      ChoirPart.bass: (
        'Kendinle düet: ikinci ses olarak tenorun rahat bir yerini söyle.',
        'Duet with yourself: add an easy bit of the tenor.',
      ),
    },
  ),
  ProgramWeek(
    25,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('turkish-sounds', 'son r, açık e', 'final r, open e'),
      ProgramItem('aksak-step', '9/8, 2+2+2+3', '9/8, 2+2+2+3'),
      ProgramItem(
        'work_ladder',
        '4. eser: birlikte, taşı',
        'piece 4: together, carry',
      ),
      ProgramItem('work_duet'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Düet: altoyla. Birlikte inip çıktığınız yerleri dinle.',
        'Duet: with the alto. Listen where you rise and fall together.',
      ),
      ChoirPart.alto: (
        'Düet: sopranoyla. Ezgiye kapılma.',
        'Duet: with the soprano. Do not get pulled into the tune.',
      ),
      ChoirPart.tenor: (
        'Düet: basla. Uzun notaları birlikte tut.',
        'Duet: with the bass. Hold the long notes together.',
      ),
      ChoirPart.bass: (
        'Düet: tenorla. Kendi notanı oynatma.',
        'Duet: with the tenor. Keep your own note still.',
      ),
    },
  ),
  ProgramWeek(
    26,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('staggered'),
      ProgramItem('missed-letter'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('aksak-speak', '9/8', '9/8'),
      ProgramItem('clap_draft-aksak-9-8', '9/8', '9/8'),
      ProgramItem('memory', '3. eser', 'piece 3'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Ezberde tiz yerleri atlamadan söyle.',
        'From memory, sing the high spots without skipping them.',
      ),
      ChoirPart.alto: (
        'Girişlerini ezberle: hangi sözden sonra, hangi notayla.',
        'Learn your entries by heart: after which word, on which note.',
      ),
      ChoirPart.tenor: (
        'Birbirine benzeyen iki yeri yan yana ezberle.',
        'Learn two similar spots side by side.',
      ),
      ChoirPart.bass: (
        'Partini önce sayarak ezberle, sonra sözle söyle.',
        'Learn your part on numbers first, then on the words.',
      ),
    },
  ),
  ProgramWeek(
    27,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('swell'),
      ProgramItem('breath-marks'),
      ProgramItem('koro_wrong_note'),
      ProgramItem('work_ladder', '4. eser: yalnız', 'piece 4: alone'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Uzun tiz cümlede nefesi komşundan farklı yerde al.',
        'In a long high phrase, breathe somewhere else than your neighbour.',
      ),
      ChoirPart.alto: (
        'Prova ertesinde kartını yap; sesin hep orta bölgede kalmasın.',
        'Do your card the day after rehearsal, so you do not stay in the middle range.',
      ),
      ChoirPart.tenor: (
        'Tiz cümleyi önce yarım sesle, sonra normal sesle söyle.',
        'Sing the high phrase at half voice, then normally.',
      ),
      ChoirPart.bass: (
        'Uzun pes notada nefesi komşundan farklı yerde al.',
        'On a long low note, breathe somewhere else than your neighbour.',
      ),
    },
  ),
  ProgramWeek(
    28,
    titleTr: 'İkinci döngü: bağımsızlık',
    titleEn: 'Second cycle: independence',
    aimTr:
        'Başka partiler söylerken satırını tut; 7/8 ve 9/8 çalış. İki yeni eser.',
    aimEn:
        'Hold your line while other parts sing, with 7/8 and 9/8. Two new pieces.',
    singing: true,
    items: [
      ProgramItem('passage', 'inerek, çıkarak', 'down and up'),
      ProgramItem('piece-pattern'),
      ProgramItem(
        'work_ladder',
        'bütün program: yalnız',
        'whole programme: alone',
      ),
      ProgramItem('work_duet'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Düet: programın en zor yerinde basla.',
        'Duet: with the bass, at the hardest spot of the programme.',
      ),
      ChoirPart.alto: (
        'Düet: programın en zor yerinde basla, sonra sopranoyla.',
        'Duet: at the hardest spot, with the bass, then the soprano.',
      ),
      ChoirPart.tenor: (
        'Düet: programın en zor yerinde basla, sonra altoyla.',
        'Duet: at the hardest spot, with the bass, then the alto.',
      ),
      ChoirPart.bass: (
        'Düet: programın en zor yerinde sopranoyla; tempo ağırlaşmasın.',
        'Duet: at the hardest spot, with the soprano; do not slow down.',
      ),
    },
  ),
  ProgramWeek(
    29,
    titleTr: 'Festival ve yoğun dönem',
    titleEn: 'Festival and busy weeks',
    aimTr: 'Beceri eklenmez; dayanıklılık, giriş-kesiş birliği ve tınlama.',
    aimEn:
        'No new skills; stamina, entries and endings together, and a ringing sound.',
    singing: true,
    items: [
      ProgramItem('piece-pattern'),
      ProgramItem('straw'),
      ProgramItem('aksak-part', 'eserdeki ölçü', 'the metre of your piece'),
      ProgramItem(
        'work_ladder',
        'program: karışık sırayla yalnız',
        'programme: alone, in mixed order',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Ezgi sende değilken geri çekil.',
        'Step back when you do not have the tune.',
      ),
      ChoirPart.alto: (
        'Yakın seslerin arasında satırını tut.',
        'Hold your line between the voices close to you.',
      ),
      ChoirPart.tenor: (
        'Yorulduğunda da tiz girişleri hafif başlat.',
        'Start high entries lightly even when tired.',
      ),
      ChoirPart.bass: (
        'Son akorlarda perdeyi ve tempoyu düşürme.',
        'Do not let the pitch or tempo sink in the last chords.',
      ),
    },
  ),
  ProgramWeek(
    30,
    titleTr: 'Festival ve yoğun dönem',
    titleEn: 'Festival and busy weeks',
    aimTr: 'Beceri eklenmez; dayanıklılık, giriş-kesiş birliği ve tınlama.',
    aimEn:
        'No new skills; stamina, entries and endings together, and a ringing sound.',
    singing: true,
    items: [
      ProgramItem('piece-pattern'),
      ProgramItem('staggered'),
      ProgramItem('entry', 'eserdeki girişler', 'entries in your piece'),
      ProgramItem('cutoff', 'eserdeki bitişler', 'endings in your piece'),
      ProgramItem('memory', 'program', 'programme'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Uzun tiz cümleyi zorlayarak bitirme; nefesi böl.',
        'Do not force the end of a long high phrase; split the breath.',
      ),
      ChoirPart.alto: (
        'Son ünsüzü sopranoyla aynı anda kapat.',
        'Close the final consonant together with the soprano.',
      ),
      ChoirPart.tenor: (
        'Bitişten önce sesi açma; aynı gürlükte bitir.',
        'Do not get louder before the ending; finish as you were.',
      ),
      ChoirPart.bass: (
        'Bitiş vuruşunu net ver; öteki sesler seni duysun.',
        'Give a clear final beat so the others can hear you.',
      ),
    },
  ),
  ProgramWeek(
    31,
    titleTr: 'Festival ve yoğun dönem',
    titleEn: 'Festival and busy weeks',
    aimTr: 'Beceri eklenmez; dayanıklılık, giriş-kesiş birliği ve tınlama.',
    aimEn:
        'No new skills; stamina, entries and endings together, and a ringing sound.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('cooldown'),
      ProgramItem('pulse_inner', '60', '60'),
      ProgramItem(
        'work_ladder',
        'program: yalnız, bir kez',
        'programme: alone, once',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Yalnız iki tiz yeri söyle, gerisini “u” ile geç.',
        'Sing only two high spots; go through the rest on “oo”.',
      ),
      ChoirPart.alto: (
        'Girişlerini bir kez söyle, sonra dinlen.',
        'Sing your entries once, then rest.',
      ),
      ChoirPart.tenor: (
        'Tiz yerleri yarım sesle geç.',
        'Sing the high spots at half voice.',
      ),
      ChoirPart.bass: (
        'İlk ve son notalarını bir kez söyle, sonra dinlen.',
        'Sing your first and last notes once, then rest.',
      ),
    },
  ),
  ProgramWeek(
    32,
    titleTr: 'Festival ve yoğun dönem',
    titleEn: 'Festival and busy weeks',
    aimTr: 'Beceri eklenmez; dayanıklılık, giriş-kesiş birliği ve tınlama.',
    aimEn:
        'No new skills; stamina, entries and endings together, and a ringing sound.',
    singing: true,
    items: [ProgramItem('body'), ProgramItem('straw'), ProgramItem('cooldown')],
  ),
  ProgramWeek(
    33,
    titleTr: 'Festival ve yoğun dönem',
    titleEn: 'Festival and busy weeks',
    aimTr: 'Beceri eklenmez; dayanıklılık, giriş-kesiş birliği ve tınlama.',
    aimEn:
        'No new skills; stamina, entries and endings together, and a ringing sound.',
    singing: true,
    items: [
      ProgramItem('cooldown'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('work_record', 'festival kaydı', 'festival recording'),
    ],
  ),
  ProgramWeek(
    34,
    titleTr: 'Sezon kapanışı',
    titleEn: 'Season finale',
    aimTr: 'Son kısa eser ve yıllık kontrol.',
    aimEn: 'One last short piece and the yearly check.',
    singing: true,
    items: [
      ProgramItem('staccato'),
      ProgramItem('siren'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('koro_clap'),
      ProgramItem(
        'work_ladder',
        '5. eser: dinle, önde',
        'piece 5: listen, in front',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        '5. eserin en tiz yerini “u” ile kur.',
        'Build the highest spot of piece 5 on “oo”.',
      ),
      ChoirPart.alto: (
        '5. eserde yakın seslerle çakıştığın yerleri işaretle.',
        'In piece 5, mark where you clash with a close voice.',
      ),
      ChoirPart.tenor: (
        '5. eserin tiz girişlerini falsetodan inerek kur.',
        'Build the high entries of piece 5 downwards from falsetto.',
      ),
      ChoirPart.bass: (
        '5. eserde partini sayarak kur.',
        'Build your part of piece 5 on numbers.',
      ),
    },
  ),
  ProgramWeek(
    35,
    titleTr: 'Sezon kapanışı',
    titleEn: 'Season finale',
    aimTr: 'Son kısa eser ve yıllık kontrol.',
    aimEn: 'One last short piece and the yearly check.',
    singing: true,
    items: [
      ProgramItem('consonant-first'),
      ProgramItem('aksak-step', '9/8 tekrar', '9/8 again'),
      ProgramItem('work_ladder', '5. eser: birlikte', 'piece 5: together'),
      ProgramItem('work_duet'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Düet: basla, cümle sonlarında.',
        'Duet: with the bass, at the phrase ends.',
      ),
      ChoirPart.alto: (
        'Düet: tenorla, birlikte yürüdüğünüz yerde.',
        'Duet: with the tenor, where you move together.',
      ),
      ChoirPart.tenor: (
        'Düet: altoyla, kesiştiğiniz yerde.',
        'Duet: with the alto, where you cross.',
      ),
      ChoirPart.bass: (
        'Düet: sopranoyla, cümle sonlarında.',
        'Duet: with the soprano, at the phrase ends.',
      ),
    },
  ),
  ProgramWeek(
    36,
    titleTr: 'Sezon kapanışı',
    titleEn: 'Season finale',
    aimTr: 'Son kısa eser ve yıllık kontrol.',
    aimEn: 'One last short piece and the yearly check.',
    singing: true,
    items: [
      ProgramItem(
        'turkish-sounds',
        'eserindeki sözcükler',
        'words from your piece',
      ),
      ProgramItem('swell'),
      ProgramItem('koro_wrong_note'),
      ProgramItem('aksak-speak', '9/8 tekrar', '9/8 again'),
      ProgramItem('clap_draft-aksak-9-8', '9/8 tekrar', '9/8 again'),
      ProgramItem(
        'work_ladder',
        '5. eser: taşı, yalnız',
        'piece 5: carry, alone',
      ),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Kart: beş ünlü. Ardından en uzun tiz notan.',
        'Card: five vowels. Then your longest high note.',
      ),
      ChoirPart.alto: (
        'Kart: inen beşli. Ardından en tiz cümlen.',
        'Card: falling five. Then your highest phrase.',
      ),
      ChoirPart.tenor: (
        'Kart: yavaşça aşağı. Ardından en tiz girişin.',
        'Card: slowly down. Then your highest entry.',
      ),
      ChoirPart.bass: (
        'Kart: küçük ve açık. Ardından en pes cümlen.',
        'Card: small and open. Then your lowest phrase.',
      ),
    },
  ),
  ProgramWeek(
    37,
    titleTr: 'Sezon kapanışı',
    titleEn: 'Season finale',
    aimTr: 'Son kısa eser ve yıllık kontrol.',
    aimEn: 'One last short piece and the yearly check.',
    singing: true,
    items: [
      ProgramItem('piece-pattern'),
      ProgramItem('staggered'),
      ProgramItem('memory', '5. eser', 'piece 5'),
    ],
    tasks: {
      ChoirPart.soprano: (
        'Eşliksiz solo: en tiz cümle.',
        'Unaccompanied: your highest phrase.',
      ),
      ChoirPart.alto: (
        'Eşliksiz solo: girişi en zor bölüm.',
        'Unaccompanied: the section with the hardest entry.',
      ),
      ChoirPart.tenor: (
        'Eşliksiz solo: tizden inen bölüm.',
        'Unaccompanied: the section that comes down from high.',
      ),
      ChoirPart.bass: (
        'Eşliksiz solo: son sekiz ölçü.',
        'Unaccompanied: the last eight bars.',
      ),
    },
  ),
  ProgramWeek(
    38,
    titleTr: 'Sezon kapanışı',
    titleEn: 'Season finale',
    aimTr: 'Son kısa eser ve yıllık kontrol.',
    aimEn: 'One last short piece and the yearly check.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('cooldown'),
      ProgramItem(
        'work_ladder',
        'program: yalnız, bir kez',
        'programme: alone, once',
      ),
    ],
  ),
  ProgramWeek(
    39,
    titleTr: 'Sezon kapanışı',
    titleEn: 'Season finale',
    aimTr: 'Son kısa eser ve yıllık kontrol.',
    aimEn: 'One last short piece and the yearly check.',
    singing: true,
    items: [
      ProgramItem('body'),
      ProgramItem('straw'),
      ProgramItem('lib_warmup'),
      ProgramItem('single_note'),
      ProgramItem('koro_rhythm_echo'),
      ProgramItem('clap_draft-aksak-5-8', '5/8', '5/8'),
      ProgramItem('clap_draft-aksak-7-8', '7/8', '7/8'),
      ProgramItem('clap_draft-aksak-9-8', '9/8', '9/8'),
      ProgramItem('range'),
    ],
  ),
  ProgramWeek(
    40,
    titleTr: 'Ses dinlenmesi',
    titleEn: 'Voice rest',
    aimTr: 'Şarkı görevi yok.',
    aimEn: 'No singing.',
    singing: false,
    items: [ProgramItem('koro_voices')],
  ),
  ProgramWeek(
    41,
    titleTr: 'Ses dinlenmesi',
    titleEn: 'Voice rest',
    aimTr: 'Şarkı görevi yok.',
    aimEn: 'No singing.',
    singing: false,
    items: [
      ProgramItem('lib_breath'),
      ProgramItem('body'),
      ProgramItem('koro_voices'),
      ProgramItem('koro_rhythm_dictation'),
    ],
  ),
  ProgramWeek(
    42,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('siren'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('koro_rhythm_echo'),
    ],
  ),
  ProgramWeek(
    43,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('lib_warmup'),
      ProgramItem('koro_rhythm_dictation'),
    ],
  ),
  ProgramWeek(
    44,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('vowels'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('clap_draft-aksak-5-8', '5/8', '5/8'),
      ProgramItem('part'),
    ],
  ),
  ProgramWeek(
    45,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('twister'),
      ProgramItem('koro_wrong_note'),
      ProgramItem('clap_draft-aksak-7-8', '7/8', '7/8'),
    ],
  ),
  ProgramWeek(
    46,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('siren'),
      ProgramItem('pulse_inner', '90', '90'),
      ProgramItem('part'),
    ],
  ),
  ProgramWeek(
    47,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: false,
    items: [],
  ),
  ProgramWeek(
    48,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('cooldown'),
      ProgramItem('koro_melody_echo'),
      ProgramItem('koro_rhythm_echo'),
    ],
  ),
  ProgramWeek(
    49,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('nasal'),
      ProgramItem('clap_draft-aksak-9-8', '9/8', '9/8'),
      ProgramItem('work_self_duet'),
    ],
  ),
  ProgramWeek(
    50,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('lib_warmup'),
      ProgramItem('passage', 'inerek', 'going down'),
      ProgramItem('koro_melodic_dictation'),
      ProgramItem('syncopation'),
      ProgramItem('part'),
    ],
  ),
  ProgramWeek(
    51,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('straw'),
      ProgramItem('pulse_attack'),
      ProgramItem('koro_wrong_note'),
    ],
  ),
  ProgramWeek(
    52,
    titleTr: 'Yaz bakımı',
    titleEn: 'Summer upkeep',
    aimTr: 'Haftada üç gün, 5–10 dakika. Amaç ilerlemek değil, geri gitmemek.',
    aimEn: 'Three days a week, 5–10 minutes. The aim is to keep what you have.',
    singing: true,
    items: [
      ProgramItem('body'),
      ProgramItem('straw'),
      ProgramItem('lib_warmup'),
      ProgramItem('single_note'),
      ProgramItem('koro_rhythm_echo'),
      ProgramItem('range'),
    ],
  ),
];
