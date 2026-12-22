import 'choir.dart';
import 'guided_blocks.dart';

/// The year programme's guided texts (KORO-YIL-01 §10 step 1,
/// docs/product/KORO_YILLIK_PROGRAM_2026-12-22.md). Same rules as
/// [GuidedBlock]: no microphone, no sound played, no score, nothing stored.
/// Developer drafts awaiting educator review (EDU-01). Odd metres show
/// metre and grouping only, no usul names (KORO-EX-01 §7, decision 5).

const palateBlock = GuidedBlock(
  id: 'palate',
  area: BlockArea.prepare,
  titleTr: 'Yumuşak damak',
  titleEn: 'Soft palate',
  introTr:
      'Damağın arkasını kaldırmayı öğren. Rahat bir notada, hafif bir sesle çalış.',
  introEn:
      'Learn to lift the back of the palate. Stay on an easy note, with a light voice.',
  steps: [
    GuidedStep(
      id: 'palate-yawn',
      titleTr: 'Esnemenin başı',
      titleEn: 'Start of a yawn',
      howTr:
          'Esneyecekmiş gibi başla ve orada dur. Boğazın arkasındaki genişliği fark et, sonra bırak. Üç kez yap.',
      howEn:
          'Begin a yawn and stop there. Notice the space at the back of your throat, then let go. Do it three times.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'palate-ng-ah',
      titleTr: '"ng"den "a"ya',
      titleEn: 'From "ng" to "ah"',
      howTr:
          'Rahat bir notada "ng" söyle (renk sözcüğündeki gibi), sonra aynı notada yavaşça "a"ya geç ve geri dön. Beş kez.',
      howEn:
          'On an easy note sing "ng" (as in "sing"), slide slowly into "ah" on the same note and back. Five times.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'palate-phrase',
      titleTr: 'Bir cümlede dene',
      titleEn: 'Try it in a phrase',
      howTr:
          'Partinden kısa bir cümleyi aynı genişlikle söyle. Sesin burnundan geliyorsa "ng–a" geçişine dön.',
      howEn:
          'Sing a short phrase of your part with the same space. If it sounds nasal, go back to "ng–ah".',
      seconds: 45,
    ),
  ],
);

const nasalBlock = GuidedBlock(
  id: 'nasal',
  area: BlockArea.voice,
  titleTr: 'Nazalden ünlüye',
  titleEn: 'From hum to vowel',
  introTr:
      'Mırıldanmadaki rahatlığı ünlüye taşı. Ses yüksekliği ve gürlük değişmesin.',
  introEn:
      'Carry the ease of a hum into the vowel. Keep the pitch and loudness the same.',
  steps: [
    GuidedStep(
      id: 'nasal-ma',
      titleTr: '"m"den "a"ya',
      titleEn: '"m" to "ah"',
      howTr:
          'Rahat bir notada "mmm" ile başla, dudaklarını yavaşça açıp "a"ya geç. Beş kez.',
      howEn:
          'Start on "mmm" on an easy note and slowly open your lips into "ah". Five times.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'nasal-ne',
      titleTr: '"n"den "e"ye',
      titleEn: '"n" to "eh"',
      howTr:
          'Aynısını "nnn" ile başlayıp "e"ye geçerek yap. Geçişte ses kesilmesin.',
      howEn:
          'Do the same from "nnn" into "eh". Do not let the sound break as you change.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'nasal-fall',
      titleTr: 'İnen beşlide',
      titleEn: 'On a falling five',
      howTr:
          '5-4-3-2-1 diye in; her notada "ma" söyle. Sonra "ne" ile tekrarla.',
      howEn:
          'Come down 5-4-3-2-1 with "mah" on each note. Then repeat with "neh".',
      seconds: 45,
    ),
  ],
);

const vowelsBlock = GuidedBlock(
  id: 'vowels',
  area: BlockArea.voice,
  titleTr: 'Ünlü dizisi',
  titleEn: 'Vowel line',
  introTr:
      'Tek nefeste, tek notada beş ünlü. Ağız şekli değişir, nota ve gürlük değişmez.',
  introEn:
      'Five vowels on one note in one breath. The mouth shape changes; the note and loudness do not.',
  steps: [
    GuidedStep(
      id: 'vowels-slow',
      titleTr: 'Yavaşça',
      titleEn: 'Slowly',
      howTr:
          'Rahat bir notada "i, e, a, o, u" söyle, araya boşluk koyma. Üç kez.',
      howEn:
          'On an easy note sing "ee, eh, ah, oh, oo" with no gaps. Three times.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'vowels-back',
      titleTr: 'Geriye doğru',
      titleEn: 'Backwards',
      howTr:
          'Aynı notada "u, o, a, e, i" söyle. Hangi ünlüde sesin inceldiğini ya da güçlendiğini dinle.',
      howEn:
          'On the same note sing "oo, oh, ah, eh, ee". Listen for a vowel that turns thin or jumps out.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'vowels-match',
      titleTr: 'Eşitle',
      titleEn: 'Even it out',
      howTr:
          'Öne çıkan ünlüyü biraz küçült, diziyi yeniden söyle. Nefesin biterse zorlamadan dur.',
      howEn:
          'Make the vowel that jumps out a little smaller and sing the line again. If you run out of breath, stop without pushing.',
      seconds: 45,
    ),
  ],
);

const passageBlock = GuidedBlock(
  id: 'passage',
  area: BlockArea.voice,
  titleTr: 'Geçiş bölgesi',
  titleEn: 'Register change',
  introTr:
      'Sesinin değiştiği bölgeyi hafif sesle tanı. Önce ses ısınmasını yap; zorlanmaya başlamadan önce dur.',
  introEn:
      'Get to know where your voice changes, using a light sound. Warm up first, and stop before it feels like effort.',
  steps: [
    GuidedStep(
      id: 'passage-down',
      titleTr: 'İnerek',
      titleEn: 'Going down',
      howTr:
          'Geçiş yerinin biraz üstünden, hafif bir "u" ile 5-4-3-2-1 diye in. Ses değişirken gücü artırma.',
      howEn:
          'Start a little above the change and come down 5-4-3-2-1 on a light "oo". Do not add force as the voice changes.',
      seconds: 45,
      skipIfPain: true,
    ),
    GuidedStep(
      id: 'passage-shift',
      titleTr: 'Yarım ses kaydır',
      titleEn: 'Move by a semitone',
      howTr:
          'Aynı kalıbı her seferinde yarım ses aşağıdan başlat. Dört beş kez yeter.',
      howEn:
          'Start the same pattern a semitone lower each time. Four or five times is enough.',
      seconds: 45,
      skipIfPain: true,
    ),
    GuidedStep(
      id: 'passage-up',
      titleTr: 'Çıkarak',
      titleEn: 'Going up',
      howTr:
          'İnerken rahatsan 1-2-3-4-5 diye hafifçe çık. Çenen kalkıyor ya da boğazın sıkışıyorsa inen kalıba dön.',
      howEn:
          'If going down is easy, climb 1-2-3-4-5 lightly. If your chin lifts or your throat tightens, go back to the falling pattern.',
      seconds: 45,
      skipIfPain: true,
    ),
  ],
);

const staccatoBlock = GuidedBlock(
  id: 'staccato',
  area: BlockArea.voice,
  titleTr: 'Kesik notalar',
  titleEn: 'Short notes',
  introTr:
      'Kısa ve hafif notalarla temiz başlangıç çalış. Karnın gevşek kalsın.',
  introEn:
      'Practise clean starts with short, light notes. Keep your belly loose.',
  steps: [
    GuidedStep(
      id: 'staccato-ha',
      titleTr: 'Tek notada "ha"',
      titleEn: '"ha" on one note',
      howTr:
          'Ayağınla yavaş bir vuruş tut. Her vuruşta rahat bir notada kısa bir "ha" söyle.',
      howEn:
          'Tap a slow beat with your foot. Sing a short "ha" on an easy note on each beat.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'staccato-fall',
      titleTr: 'İnen beşlide',
      titleEn: 'On a falling five',
      howTr:
          '5-4-3-2-1 notalarını kısa "ha"larla söyle. Aralarda sessizlik olsun ama vuruş sürsün.',
      howEn:
          'Sing 5-4-3-2-1 on short "ha"s. Leave silence between them while the beat goes on.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'staccato-legato',
      titleTr: 'Kesik ve bağlı',
      titleEn: 'Short, then joined',
      howTr:
          'Aynı beş notayı önce kesik, sonra tek nefeste bağlı söyle. Notalar iki söyleyişte de aynı yerde olsun.',
      howEn:
          'Sing the same five notes short, then joined in one breath. The notes should sit in the same place both times.',
      seconds: 45,
    ),
  ],
);

const swellBlock = GuidedBlock(
  id: 'swell',
  area: BlockArea.voice,
  titleTr: 'Dinamik uzatma',
  titleEn: 'Swell on one note',
  introTr:
      'Rahat bir notada hafif başla, biraz aç, yeniden küçült. Hiçbir yerde bağırma.',
  introEn:
      'On an easy note start soft, open up a little and come back. Never shout.',
  steps: [
    GuidedStep(
      id: 'swell-soft',
      titleTr: 'Hafif tut',
      titleEn: 'Hold it soft',
      howTr: 'Notayı dört vuruş boyunca hafif ve aynı gürlükte tut. Üç kez.',
      howEn: 'Hold the note softly and evenly for four beats. Three times.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'swell-grow',
      titleTr: 'Aç ve küçült',
      titleEn: 'Open and close',
      howTr:
          'Dört vuruşta biraz aç, dört vuruşta küçült. Ses açılırken tizleşmesin, küçülürken pesleşmesin.',
      howEn:
          'Open up a little over four beats and come back over four. Do not drift up as you grow or down as you fade.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'swell-part',
      titleTr: 'Partinde dene',
      titleEn: 'Try it in your part',
      howTr:
          'Partindeki uzun bir notayı aynı biçimde söyle. Şefin nüans yazdıysa onu izle.',
      howEn:
          'Sing a long note of your part the same way. Follow your conductor\'s dynamics if there are any.',
      seconds: 45,
    ),
  ],
);

const piecePatternBlock = GuidedBlock(
  id: 'piece-pattern',
  area: BlockArea.voice,
  titleTr: 'Eserden kalıp',
  titleEn: 'Pattern from your piece',
  introTr:
      'Partindeki zor üç beş notayı ısınma kalıbına çevir. Partisyonun yanında olsun.',
  introEn:
      'Turn three to five hard notes of your part into a warm-up pattern. Have your score with you.',
  steps: [
    GuidedStep(
      id: 'piece-pattern-pick',
      titleTr: 'Yeri seç',
      titleEn: 'Pick the spot',
      howTr:
          'Atladığın ya da takıldığın üç beş notayı seç. Notaları "u" ile, sözsüz ve yavaş söyle.',
      howEn:
          'Pick three to five notes where you leap or stumble. Sing them slowly on "oo", without words.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'piece-pattern-move',
      titleTr: 'Kaydır',
      titleEn: 'Move it',
      howTr:
          'Aynı kalıbı yarım ses pesten, sonra yarım ses daha pesten söyle. Rahatsa tize doğru da dene.',
      howEn:
          'Sing the same pattern a semitone lower, then lower again. If it is easy, try it higher too.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'piece-pattern-back',
      titleTr: 'Yerine koy',
      titleEn: 'Put it back',
      howTr:
          'Kalıbı kendi notalarında, sözüyle ve bir önceki ölçüyle birlikte söyle.',
      howEn: 'Sing it on its own notes, with the words and the bar before it.',
      seconds: 45,
    ),
  ],
);

const vowelSetBlock = GuidedBlock(
  id: 'vowel-set',
  area: BlockArea.diction,
  titleTr: 'Ünlü takımı',
  titleEn: 'Vowel set',
  introTr:
      'Koroda sesler aynı ünlüde birleşir. Kendi ünlülerini önce tek notada kur.',
  introEn:
      'Choir voices join on the same vowel. Build your own on one note first.',
  steps: [
    GuidedStep(
      id: 'vowel-set-round',
      titleTr: '"u" ve "o"',
      titleEn: '"oo" and "oh"',
      howTr:
          'Rahat bir notada "u", sonra "o" uzat. Dudakların yuvarlak, çenen gevşek olsun.',
      howEn:
          'On an easy note hold "oo", then "oh". Keep your lips round and your jaw loose.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'vowel-set-open',
      titleTr: '"a"ya aç',
      titleEn: 'Open to "ah"',
      howTr: '"o"dan "a"ya geç. Ağzın yana değil, aşağı açılsın.',
      howEn: 'Move from "oh" to "ah". Open downwards, not sideways.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'vowel-set-front',
      titleTr: '"e" ve "i"',
      titleEn: '"eh" and "ee"',
      howTr:
          '"o"daki genişliği koruyarak "e" ve "i" söyle. Dudakların gülümser gibi gerilmesin.',
      howEn:
          'Keep the space of "oh" while you sing "eh" and "ee". Do not stretch your lips into a smile.',
      seconds: 45,
    ),
  ],
);

const textRhythmBlock = GuidedBlock(
  id: 'text-rhythm',
  area: BlockArea.diction,
  titleTr: 'Sözü ritimde konuş',
  titleEn: 'Speak the words in rhythm',
  introTr:
      'Partinin sözünü nota olmadan, kendi ritminde konuş. Partisyonun yanında olsun.',
  introEn:
      'Speak the words of your part in their own rhythm, without notes. Have your score with you.',
  steps: [
    GuidedStep(
      id: 'text-rhythm-slow',
      titleTr: 'Yavaş konuş',
      titleEn: 'Speak slowly',
      howTr:
          'Ayağınla vuruş tut. Bir cümleyi yavaş ve yazıldığı ritimde konuş.',
      howEn:
          'Tap the beat with your foot. Speak one phrase slowly in its written rhythm.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'text-rhythm-faster',
      titleTr: 'Bir kademe hızlı',
      titleEn: 'One step faster',
      howTr: 'Aynı cümleyi biraz daha hızlı konuş. Hece yutuyorsan yavaşla.',
      howEn:
          'Speak the same phrase a little faster. If you swallow a syllable, slow down.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'text-rhythm-one-note',
      titleTr: 'Tek notada',
      titleEn: 'On one note',
      howTr:
          'Sözü aynı ritimde, rahat tek bir notada söyle. Sonra kendi notalarınla dene.',
      howEn:
          'Sing the words in the same rhythm on one easy note. Then try your own notes.',
      seconds: 60,
    ),
  ],
);

const consonantFirstBlock = GuidedBlock(
  id: 'consonant-first',
  area: BlockArea.diction,
  titleTr: 'Ünsüz önce, ünlü vuruşta',
  titleEn: 'Consonant first, vowel on the beat',
  introTr: 'Ünsüz vuruştan az önce gelir, ünlü tam vuruşta başlar.',
  introEn:
      'The consonant comes just before the beat; the vowel starts right on it.',
  steps: [
    GuidedStep(
      id: 'consonant-first-syllables',
      titleTr: 'Beş hece',
      titleEn: 'Five syllables',
      howTr:
          'Ayağınla yavaş vuruş tut. Tek notada, her vuruşa bir hece: "da, ma, la, va, za".',
      howEn:
          'Tap a slow beat with your foot. On one note, one syllable per beat: "dah, mah, lah, vah, zah".',
      seconds: 45,
    ),
    GuidedStep(
      id: 'consonant-first-long',
      titleTr: 'Uzun ünsüz',
      titleEn: 'Long consonant',
      howTr:
          '"m", "l", "v" ve "z"yi vuruştan önce duyur, ünlüyü ayağın yere değerken aç.',
      howEn:
          'Let "m", "l", "v" and "z" sound before the beat; open the vowel as your foot lands.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'consonant-first-phrase',
      titleTr: 'Partinde dene',
      titleEn: 'Try it in your part',
      howTr:
          'Partinden ünsüzle başlayan bir giriş seç. Ünlüyü vuruşa getirerek üç kez söyle.',
      howEn:
          'Pick an entry in your part that starts with a consonant. Sing it three times with the vowel on the beat.',
      seconds: 45,
    ),
  ],
);

const finalConsonantBlock = GuidedBlock(
  id: 'final-consonant',
  area: BlockArea.diction,
  titleTr: 'Son ünsüz',
  titleEn: 'Final consonant',
  introTr: 'Son harf ne erken ne geç: kararlaştırılan vuruşta, kısa ve net.',
  introEn:
      'The last letter is neither early nor late: short and clear, on the agreed beat.',
  steps: [
    GuidedStep(
      id: 'final-consonant-words',
      titleTr: 'Beş sözcük',
      titleEn: 'Five words',
      howTr:
          '"dört, renk, üst, ses, yol" sözcüklerini konuş. Son harfleri duyulsun ama arkasına ünlü eklenmesin.',
      howEn:
          'Say "heart, ring, last, voice, hall". Let the last letters be heard without adding a vowel after them.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'final-consonant-hold',
      titleTr: 'Tut ve kapat',
      titleEn: 'Hold and close',
      howTr:
          'Her sözcüğün ünlüsünü tek notada üç vuruş uzat, son harfini dördüncü vuruşta söyle.',
      howEn:
          'Hold the vowel of each word on one note for three beats and place the last letter on beat four.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'final-consonant-phrase',
      titleTr: 'Cümle sonu',
      titleEn: 'End of a phrase',
      howTr:
          'Partinden bir cümlenin son sözcüğünü aynı biçimde bitir. Şefin kesiş vuruşunu söylediyse onu kullan.',
      howEn:
          'Finish the last word of a phrase in your part the same way. If your conductor gave a cut-off beat, use it.',
      seconds: 45,
    ),
  ],
);

const turkishSoundsBlock = GuidedBlock(
  id: 'turkish-sounds',
  area: BlockArea.diction,
  titleTr: 'Türkçe sorunlu sesler',
  titleEn: 'Tricky Turkish sounds',
  introTr:
      'Şarkıda en çok bozulan dört ses: ğ, ı, son r ve açık e. Önce konuş, sonra tek notada söyle.',
  introEn:
      'Four Turkish sounds that suffer most in singing: ğ, ı, final r and open e. Speak first, then sing on one note.',
  steps: [
    GuidedStep(
      id: 'turkish-sounds-soft-g',
      titleTr: 'ğ',
      titleEn: 'ğ',
      howTr:
          '"dağ, ağaç, yağmur" de. ğ önceki ünlüyü uzatır; boğazda ayrı bir ses çıkarma. Sonra tek notada söyle.',
      howEn:
          'Say "dağ, ağaç, yağmur". The ğ lengthens the vowel before it; make no separate throat sound. Then sing them on one note.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'turkish-sounds-dotless-i',
      titleTr: 'ı',
      titleEn: 'ı',
      howTr:
          '"ışık, kırık, yıldız" de. Dilin geride ve gevşek kalsın, ses sıkışmasın. Sonra tek notada söyle.',
      howEn:
          'Say "ışık, kırık, yıldız". Keep the tongue back and loose so the sound is not squeezed. Then sing them on one note.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'turkish-sounds-final-r',
      titleTr: 'Son r',
      titleEn: 'Final r',
      howTr:
          '"bir, var, gider" de. Son r kısa olsun, hışırdamasın. Sonra tek notada söyle.',
      howEn:
          'Say "bir, var, gider". Keep the final r short, without a hiss. Then sing them on one note.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'turkish-sounds-open-e',
      titleTr: 'Açık e',
      titleEn: 'Open e',
      howTr:
          '"ben, sen, gel" de. Ağzın yana yayılmadan aç. Sonra tek notada söyle.',
      howEn:
          'Say "ben, sen, gel". Open without spreading your mouth sideways. Then sing them on one note.',
      seconds: 45,
    ),
  ],
);

const twisterBlock = GuidedBlock(
  id: 'twister',
  area: BlockArea.diction,
  titleTr: 'Tekerleme',
  titleEn: 'Tongue twister',
  introTr: 'Önce netlik, sonra hız. Çenen gevşek kalsın.',
  introEn: 'Clear first, fast later. Keep your jaw loose.',
  steps: [
    GuidedStep(
      id: 'twister-slow',
      titleTr: 'Yavaş ve net',
      titleEn: 'Slow and clear',
      howTr:
          '"Kartal kalkar dal sarkar, dal sarkar kartal kalkar." Yavaşça, her heceyi duyurarak söyle.',
      howEn:
          '"Red lorry, yellow lorry." Say it slowly and let every syllable be heard.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'twister-faster',
      titleTr: 'Hızlan',
      titleEn: 'Speed up',
      howTr:
          'Üç kez söyle, her seferinde biraz hızlan. Heceler karışınca bir önceki hıza dön.',
      howEn:
          'Say it three times, a little faster each time. When syllables blur, go back to the last clear speed.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'twister-one-note',
      titleTr: 'Tek notada',
      titleEn: 'On one note',
      howTr: 'Aynı tekerlemeyi rahat bir notada, net kaldığın hızda söyle.',
      howEn:
          'Sing the same twister on an easy note at a speed that stays clear.',
      seconds: 45,
    ),
  ],
);

const missedLetterBlock = GuidedBlock(
  id: 'missed-letter',
  area: BlockArea.diction,
  titleTr: 'Hangi harfi kaçırdım?',
  titleEn: 'Which letter did I miss?',
  introTr:
      'Kendi kaydını dinleyip kaybolan harfi bul. Bu ekran kayıt yapmaz; telefonunun ses kaydedicisini kullan.',
  introEn:
      'Listen to yourself and find the letter that got lost. This screen does not record; use your phone\'s voice recorder.',
  steps: [
    GuidedStep(
      id: 'missed-letter-record',
      titleTr: 'Bir cümle kaydet',
      titleEn: 'Record a phrase',
      howTr:
          'Partinden sözlü bir cümleyi kaydet. Tek seferde söyle, durup düzeltme.',
      howEn:
          'Record one phrase of your part with its words. Sing it once, without stopping to fix it.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'missed-letter-listen',
      titleTr: 'Dinle',
      titleEn: 'Listen',
      howTr:
          'Partisyona bakarak dinle. Duymadığın ya da geç gelen harfleri işaretle.',
      howEn:
          'Listen with the score. Mark the letters you cannot hear or that come late.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'missed-letter-again',
      titleTr: 'Yeniden söyle',
      titleEn: 'Sing it again',
      howTr:
          'Yalnız bir harf seç ve cümleyi o harfe dikkat ederek yeniden kaydet. İki kaydı karşılaştır.',
      howEn:
          'Pick just one letter and record the phrase again with it in mind. Compare the two.',
      seconds: 60,
    ),
  ],
);

const breathMarksBlock = GuidedBlock(
  id: 'breath-marks',
  area: BlockArea.part,
  titleTr: 'Nefes yeri',
  titleEn: 'Breath marks',
  introTr:
      'Nefesi cümlenin neresinde alacağını önceden seç. Partisyonun ve kalemin yanında olsun.',
  introEn:
      'Decide in advance where to breathe in the phrase. Have your score and a pencil.',
  steps: [
    GuidedStep(
      id: 'breath-marks-mark',
      titleTr: 'İşaretle',
      titleEn: 'Mark',
      howTr:
          'Bir cümle seç, sözün anlamını bölmeyen nefes yerlerini işaretle. Şefinin işareti varsa onu kullan.',
      howEn:
          'Pick a phrase and mark breaths that do not split its meaning. Use your conductor\'s marks if there are any.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'breath-marks-speak',
      titleTr: 'Konuşarak',
      titleEn: 'Speaking',
      howTr:
          'Cümleyi ritminde konuş; yalnız işaretli yerlerde, sessizce nefes al.',
      howEn:
          'Speak the phrase in rhythm; breathe quietly and only at the marks.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'breath-marks-sing',
      titleTr: 'Söyleyerek',
      titleEn: 'Singing',
      howTr:
          'Aynı cümleyi üç kez söyle. Nefesten sonra vuruşu bekletmeden gir. Nefes yetmiyorsa bir işaret daha ekle.',
      howEn:
          'Sing the phrase three times. Come back in without delaying the beat. If you run short, add another mark.',
      seconds: 60,
    ),
  ],
);

const staggeredBlock = GuidedBlock(
  id: 'staggered',
  area: BlockArea.part,
  titleTr: 'Kademeli nefes',
  titleEn: 'Staggered breathing',
  introTr:
      'Koroda uzun nota kesilmesin diye herkes başka yerde nefes alır. Burada sessizce çıkıp dönmeyi çalış.',
  introEn:
      'In a choir everyone breathes at a different spot so a long note never stops. Practise leaving and coming back quietly.',
  steps: [
    GuidedStep(
      id: 'staggered-leave',
      titleTr: 'Sönerek çık',
      titleEn: 'Fade out',
      howTr:
          'Rahat bir notayı uzat. Ölçü başı olmayan bir yerde sesi küçülterek bırak; son nefesine kadar bekleme.',
      howEn:
          'Hold an easy note. Fade out somewhere that is not the start of a bar; do not wait until you are out of air.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'staggered-return',
      titleTr: 'Yumuşak dön',
      titleEn: 'Come back softly',
      howTr:
          'Sessizce nefes al, iki vuruş içinde aynı notaya aynı ünlüyle hafifçe dön. Dört kez.',
      howEn:
          'Breathe quietly and return softly to the same note and vowel within two beats. Four times.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'staggered-part',
      titleTr: 'Partinde dene',
      titleEn: 'Try it in your part',
      howTr:
          'Partindeki uzun bir notada nefes yerini seç. Provada yanındakinden farklı bir yer olsun.',
      howEn:
          'Choose your breath in a long note of your part. In rehearsal, make it a different spot from your neighbour\'s.',
      seconds: 45,
    ),
  ],
);

const memoryBlock = GuidedBlock(
  id: 'memory',
  area: BlockArea.part,
  titleTr: 'Ezber',
  titleEn: 'By heart',
  introTr:
      'Küçük bir bölümü partisyonsuz söyle. Önce kolayca bildiğin bir yer seç.',
  introEn:
      'Sing a small section without the score. Start with one you know fairly well.',
  steps: [
    GuidedStep(
      id: 'memory-look',
      titleTr: 'Bak ve söyle',
      titleEn: 'Look and sing',
      howTr:
          'Dört ölçüyü partisyona bakarak bir kez söyle. İlk notana ve ilk sözcüğüne dikkat et.',
      howEn:
          'Sing four bars once with the score. Notice your first note and first word.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'memory-cover',
      titleTr: 'Kapat ve söyle',
      titleEn: 'Cover and sing',
      howTr:
          'Partisyonu kapat, aynı dört ölçüyü söyle. Takılırsan dur, yalnız o yere bak ve baştan al.',
      howEn:
          'Cover the score and sing the same four bars. If you get stuck, look only at that spot and start over.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'memory-join',
      titleTr: 'Birleştir',
      titleEn: 'Join up',
      howTr:
          'Önündeki dört ölçüyü ekle ve ikisini partisyonsuz söyle. Yarın yeniden dene.',
      howEn:
          'Add the four bars before it and sing both without the score. Try again tomorrow.',
      seconds: 60,
    ),
  ],
);

const entryBlock = GuidedBlock(
  id: 'entry',
  area: BlockArea.rhythm,
  titleTr: 'Zamanında giriş',
  titleEn: 'Entering on time',
  introTr:
      'Nefesi vuruşa yerleştir, bir sonraki vuruşta gir. Vuruşu ayağınla tut.',
  introEn:
      'Place your breath on a beat and enter on the next one. Tap the beat with your foot.',
  steps: [
    GuidedStep(
      id: 'entry-on-one',
      titleTr: 'Birde gir',
      titleEn: 'Enter on one',
      howTr:
          '"bir, iki, üç" say, dörtte sessizce nefes al, birde rahat bir notayla gir. Beş kez.',
      howEn:
          'Count "one, two, three", breathe quietly on four and enter on one with an easy note. Five times.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'entry-other-beat',
      titleTr: 'Başka vuruşta gir',
      titleEn: 'Enter on another beat',
      howTr: 'Aynısını üçte girerek yap: "bir" say, ikide nefes al, üçte gir.',
      howEn:
          'Do the same entering on three: count "one", breathe on two, enter on three.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'entry-part',
      titleTr: 'Partinde dene',
      titleEn: 'Try it in your part',
      howTr:
          'Partinden sustan sonra gelen bir giriş seç. Susları say, bir vuruş önce nefes al ve gir.',
      howEn:
          'Pick an entry after a rest in your part. Count the rests, breathe one beat before and enter.',
      seconds: 45,
    ),
  ],
);

const cutoffBlock = GuidedBlock(
  id: 'cutoff',
  area: BlockArea.rhythm,
  titleTr: 'Ortak kesiş',
  titleEn: 'Ending together',
  introTr:
      'Son notayı canın istediği yerde değil, kararlaştırılan vuruşta bırak. Vuruşu ayağınla tut.',
  introEn:
      'Let go of the last note on the agreed beat, not when you feel like it. Tap the beat with your foot.',
  steps: [
    GuidedStep(
      id: 'cutoff-four',
      titleTr: 'Dört vuruş tut',
      titleEn: 'Hold four beats',
      howTr:
          'Rahat bir notayı "a" ile birde başlat, dört vuruş tut ve yeni birde bırak. Beş kez.',
      howEn:
          'Start an easy "ah" on one, hold four beats and release on the next one. Five times.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'cutoff-three',
      titleTr: 'Üç vuruş tut',
      titleEn: 'Hold three beats',
      howTr:
          'Bu kez dörtte bırak. Bırakırken gürlüğü artırma, notayı kaydırma.',
      howEn:
          'This time release on four. Do not get louder or slide as you let go.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'cutoff-part',
      titleTr: 'Partinde dene',
      titleEn: 'Try it in your part',
      howTr:
          'Partindeki bir cümle sonunu seç, kesiş vuruşunu işaretle ve üç kez aynı yerde bitir.',
      howEn:
          'Pick a phrase ending in your part, mark the release beat and finish there three times.',
      seconds: 45,
    ),
  ],
);

const aksakStepBlock = GuidedBlock(
  id: 'aksak-step',
  area: BlockArea.rhythm,
  titleTr: 'Aksak: adımla',
  titleEn: 'Odd metres: step them',
  introTr:
      'Uzun ve kısa grupları bedeninle hisset. Bu ekran ses çalmaz; sayarak yürü. Düz ve boş bir yerde yap.',
  introEn:
      'Feel the long and short groups in your body. This screen plays no sound; count as you walk. Use a flat, clear space.',
  steps: [
    GuidedStep(
      id: 'aksak-step-five',
      titleTr: '5/8 (2+3)',
      titleEn: '5/8 (2+3)',
      howTr:
          '"bir-ki, bir-ki-üç" diye eşit hızda say. Her "bir"de adım at: önce kısa, sonra uzun.',
      howEn:
          'Count evenly "one-two, one-two-three". Step on every "one": short, then long.',
      seconds: 45,
      skipIfPain: true,
    ),
    GuidedStep(
      id: 'aksak-step-seven-a',
      titleTr: '7/8 (2+2+3)',
      titleEn: '7/8 (2+2+3)',
      howTr:
          '"bir-ki, bir-ki, bir-ki-üç" say. Adımların kısa, kısa, uzun olsun.',
      howEn:
          'Count "one-two, one-two, one-two-three". Your steps go short, short, long.',
      seconds: 45,
      skipIfPain: true,
    ),
    GuidedStep(
      id: 'aksak-step-seven-b',
      titleTr: '7/8 (3+2+2)',
      titleEn: '7/8 (3+2+2)',
      howTr:
          '"bir-ki-üç, bir-ki, bir-ki" say. Adımların uzun, kısa, kısa olsun.',
      howEn:
          'Count "one-two-three, one-two, one-two". Your steps go long, short, short.',
      seconds: 45,
      skipIfPain: true,
    ),
    GuidedStep(
      id: 'aksak-step-nine',
      titleTr: '9/8 (2+2+2+3)',
      titleEn: '9/8 (2+2+2+3)',
      howTr:
          '"bir-ki, bir-ki, bir-ki, bir-ki-üç" say. Üç kısa, bir uzun adım at.',
      howEn:
          'Count "one-two, one-two, one-two, one-two-three". Take three short steps and one long.',
      seconds: 45,
      skipIfPain: true,
    ),
  ],
);

const aksakSpeakBlock = GuidedBlock(
  id: 'aksak-speak',
  area: BlockArea.rhythm,
  titleTr: 'Aksak: hecele',
  titleEn: 'Odd metres: say them',
  introTr:
      'İkili gruba "bir-ki", üçlü gruba "bir-ki-üç" de. Bütün heceler eşit hızda; yalnız "bir" biraz belirgin.',
  introEn:
      'Say "one-two" for a group of two and "one-two-three" for three. All syllables are even; only "one" stands out a little.',
  steps: [
    GuidedStep(
      id: 'aksak-speak-five',
      titleTr: '5/8 (2+3)',
      titleEn: '5/8 (2+3)',
      howTr: '"bir-ki, bir-ki-üç." Sekiz kez, araya durak koymadan.',
      howEn: '"one-two, one-two-three." Eight times, with no pause in between.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'aksak-speak-seven-a',
      titleTr: '7/8 (2+2+3)',
      titleEn: '7/8 (2+2+3)',
      howTr:
          '"bir-ki, bir-ki, bir-ki-üç." Sekiz kez. Üçlü grubu ikiye sıkıştırma.',
      howEn:
          '"one-two, one-two, one-two-three." Eight times. Do not squeeze the three into a two.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'aksak-speak-seven-b',
      titleTr: '7/8 (3+2+2)',
      titleEn: '7/8 (3+2+2)',
      howTr: '"bir-ki-üç, bir-ki, bir-ki." Sekiz kez. Uzun grup bu kez başta.',
      howEn:
          '"one-two-three, one-two, one-two." Eight times. This time the long group comes first.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'aksak-speak-nine',
      titleTr: '9/8 (2+2+2+3)',
      titleEn: '9/8 (2+2+2+3)',
      howTr: '"bir-ki, bir-ki, bir-ki, bir-ki-üç." Sekiz kez.',
      howEn: '"one-two, one-two, one-two, one-two-three." Eight times.',
      seconds: 45,
    ),
  ],
);

const aksakPartBlock = GuidedBlock(
  id: 'aksak-part',
  area: BlockArea.rhythm,
  titleTr: 'Aksak: partinde',
  titleEn: 'Odd metres: in your part',
  introTr:
      'Koronun aksak bir eseri varsa onunla çalış. Gruplamayı bilmiyorsan önce şefine sor.',
  introEn:
      'Use an odd-metre piece from your choir. If you do not know its grouping, ask your conductor first.',
  steps: [
    GuidedStep(
      id: 'aksak-part-mark',
      titleTr: 'Grupları işaretle',
      titleEn: 'Mark the groups',
      howTr: 'Dört ölçüde her grubun ilk notasını işaretle.',
      howEn: 'In four bars, mark the first note of every group.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'aksak-part-speak',
      titleTr: 'Sözle ve vuruşla',
      titleEn: 'Words and taps',
      howTr: 'Sözü ritminde konuş, grup başlarını dizine hafifçe vur.',
      howEn:
          'Speak the words in rhythm and tap the group starts lightly on your knee.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'aksak-part-sing',
      titleTr: 'Söyle',
      titleEn: 'Sing',
      howTr:
          'Aynı dört ölçüyü notalarıyla söyle, dizine vurmayı sürdür. Uzun grupta acele etme.',
      howEn:
          'Sing the same four bars on their notes and keep tapping. Do not rush the long group.',
      seconds: 60,
    ),
  ],
);

/// In the order the tab lists them.
const practiceBlocks = [
  palateBlock,
  nasalBlock,
  vowelsBlock,
  passageBlock,
  staccatoBlock,
  swellBlock,
  piecePatternBlock,
  vowelSetBlock,
  textRhythmBlock,
  consonantFirstBlock,
  finalConsonantBlock,
  turkishSoundsBlock,
  twisterBlock,
  missedLetterBlock,
  breathMarksBlock,
  staggeredBlock,
  memoryBlock,
  entryBlock,
  cutoffBlock,
  aksakStepBlock,
  aksakSpeakBlock,
  aksakPartBlock,
];

List<GuidedBlock> practiceBlocksOf(BlockArea area) => [
  for (final b in practiceBlocks)
    if (b.area == area) b,
];

/// Every guided block of the choir mode, for the teacher review board.
List<GuidedBlock> get allGuidedBlocks => [
  bodyBlock,
  strawBlock,
  sirenBlock,
  ...practiceBlocks,
  for (final p in ChoirPart.values) partBlock(p),
  coolDownBlock,
];
