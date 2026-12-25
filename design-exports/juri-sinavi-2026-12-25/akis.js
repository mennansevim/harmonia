// Sınavın sırası. Ses dinlenmez, ölçülmez; "sıra sende" süreleri örnektir.
const $ = (s, k = document) => k.querySelector(s), tel = $('#tel');
const AZ = matchMedia('(prefers-reduced-motion:reduce)').matches;
const ayar = { konusma: 'yazi', ara: 'guzel', tekrar: 'bir', kes: 'evet', ses: 'kalin', boy: 'buyuk', adlar: 'acik' };
const AYAR = {
  ara: ['Bölüm arasında', { guzel: '“Güzel, devam”', notr: 'Nötr söz' }],
  tekrar: ['Tekrar isteme', { bir: 'Bir kez', yok: 'Yok' }],
  kes: ['Eser', { evet: 'Jüri yarıda keser', hayir: 'Sonuna kadar' }],
  ses: ['Piyanonun yeri', { kalin: 'Kalın sesler', ince: 'İnce sesler' }],
  konusma: ['Jürinin konuşması', { yazi: 'Yalnız yazı', gecici: 'Bilgisayar sesi' }],
  boy: ['Telefon', { buyuk: '390', kucuk: '320' }],
  adlar: ['Klip adları', { acik: 'Göster', kapali: 'Gizle' }],
};
const DUR = 'durduruldu'; let ctl = null, simdi = -1, tekrarSayisi = 0, yapilan = new Set(), secim = null, geciciSes = null, duzey = 0, acikMik = false;

const dur = (ms) => { const s = ctl.signal; return new Promise((ok, no) => { if (s.aborted) return no(DUR); const t = setTimeout(ok, ms); s.addEventListener('abort', () => { clearTimeout(t); no(DUR); }, { once: true }); }); };
// Düğmelerden birini ya da süreyi bekler; basılanın adını döndürür.
function bekle(dugmeler, ms) {
  const s = ctl.signal, d = $('.dug'); d.replaceChildren(...dugmeler.map(([ad, yazi, sinif = '']) => { const b = document.createElement('button'); b.className = sinif; b.dataset.ad = ad; b.textContent = yazi; return b; }));
  return new Promise((ok, no) => {
    if (s.aborted) return no(DUR); let t = 0; const son = (v) => { clearTimeout(t); d.onclick = null; if (v !== DUR) d.replaceChildren(); v === DUR ? no(DUR) : ok(v); };
    if (ms) t = setTimeout(() => son('sure'), ms); d.onclick = (e) => { const b = e.target.closest('button'); if (b) son(b.dataset.ad); }; s.addEventListener('abort', () => son(DUR), { once: true });
  });
}

function yaz(kim, soz, alt = '', mik = false) {
  $('.kim').innerHTML = (mik ? '<i></i>' : '') + kim; $('.soz').textContent = soz; if (alt) { const s = document.createElement('small'); s.textContent = alt; $('.soz').append(s); }
  acikMik = mik; tel.classList.toggle('sira', mik);
}
const on = (k) => { for (const x of ['A', 'P']) { const c = Klip.el[x]?.kok.classList; c?.toggle('on', x === k); c?.toggle('geri', x !== k); } };
const hal = (a, p) => { Klip.goster('A', a); Klip.goster('P', p); };
const baslik = (b, alt = '') => { $('.ustserit b').textContent = b; $('.ustserit small').textContent = alt; };

function konustur(id) {
  if (ayar.konusma !== 'gecici' || !geciciSes) return null; const u = new SpeechSynthesisUtterance(SOZ[id]); u.voice = geciciSes; u.lang = 'tr-TR'; u.pitch = id[0] === 'P' ? .75 : 1.05;
  return new Promise(r => { u.onend = u.onerror = r; speechSynthesis.speak(u); setTimeout(r, 15000); });
}
async function soyle(id) {
  const k = id[0]; Klip.goster(k === 'A' ? 'P' : 'A', k === 'A' ? 'P-dinliyor' : 'A-dinliyor'); on(k); const video = Klip.goster(k, id); yaz(KISI[k].ad, SOZ[id]);
  await Promise.race([video || konustur(id) || dur(sozSuresi(id) * 1000), bekle([['gec', 'Geç', 'sade']])]); $('.dug').replaceChildren(); $('.dug').onclick = null; speechSynthesis?.cancel();
  if (ctl.signal.aborted) throw DUR; Klip.goster(k, k + '-dinliyor'); await dur(260);
}
// Piyano sussun, yarım saniye geçsin, sonra sıra öğrencinin.
async function cal(notalar, hiz, son = 1.6) { const t = Ses.ham() + .15; for (const [m, v, s] of notalar) Ses.cal(m, t + v * hiz, s * hiz, .9); const u = Math.max(...notalar.map(n => n[1] * hiz)); await dur((u + son) * 1000 + 150); }
const sira = async (baslikYazi, alt, ms, dug) => { hal('A-yaziyor', 'P-dinliyor'); on('A'); yaz('Mikrofon açık', baslikYazi, alt, true); const r = await bekle(dug, ms); yaz('', ''); return r; };
async function soru(notalar, hiz, son, alt, ms) {
  for (let hak = ayar.tekrar === 'bir' ? 1 : 0; ; hak--) {
    hal('A-dinliyor', 'P-caliyor'); on('P'); yaz('Mikrofon kapalı', 'Dinle'); await cal(notalar, hiz, son); await dur(450);
    const r = await sira('Sıra sende', alt, ms, [...(hak > 0 ? [['tekrar', 'Tekrar rica edebilir miyim?', 'ikinci']] : []), ['bitti', 'Bitirdim']]);
    if (r !== 'tekrar') return dur(500); tekrarSayisi++; await soyle('P04-tekrar');
  }
}

const taban = () => ayar.ses === 'ince' ? 60 : 48, araSoz = (a, b) => ayar.ara === 'guzel' ? a : b;
const BOLUM = [
  ['Kapı', kapi],
  ['Karşılama', async () => {
    hal('A-dinliyor', 'P-dinliyor'); await dur(700); await soyle('A01-karsilama'); await sira('Adını söyle', '', 5000, [['bitti', 'Söyledim']]);
    for (const s of ['A02-siralama', 'A03-eser-haberi', 'A04-rahatla']) await soyle(s); hal('A-dinliyor', 'P-dinliyor'); yaz('', 'Hazır olunca başla', 'Acele etme, bir nefes al.'); await bekle([['hazir', 'Hazırım']]);
  }],
  ['Tek ses', async () => { const s = [7, 4, 9]; for (let i = 0; i < 3; i++) { baslik('Tek ses', `${i + 1} / 3`); await soyle(['P01-tek-ses', 'P02-ikincisi', 'P03-sonuncusu'][i]); await soru([[taban() + s[i], 0, 1.9]], 1, 2, '“Na” ile aynı sesi söyle', 4500); } }],
  ['2, 3 ve 4 ses', async () => { hal('A-dinliyor', 'P-dinliyor'); on('P'); yaz('Provada kapalı', 'İki, üç ve dört ses senin piyano kayıtlarını bekliyor.', 'Kayıtlar gelince jüri burada soracak.'); await bekle([['gec', 'Devam et']]); }, true],
  ['Ezgi', async () => { await soyle(araSoz('A05-ezgiye-gecis', 'A05b-ezgiye-gecis-notr')); await soyle('P05-ezgi'); await soru([0, 4, 2, 5, 4].map((n, i) => [taban() + n, i, .95]), .7, 1.5, 'Aynı ezgiyi söyle', 6500); }],
  ['Ritim', async () => {
    const r = (v) => v.map(x => [taban() + 9, x, .45]); baslik('Ritim', '1 / 2'); await soyle('P06-ritim'); await soru(r([0, 1, 2, 2.5, 3, 4]), .68, .9, 'Aynı ritmi alkışla', 5500);
    baslik('Ritim', '2 / 2 · 5/8'); await soyle('P07-aksak'); await soru(r([0, 2, 5, 7, 10]).map(([m, v]) => [m, v, 1.3]), 60 / 220, .9, 'Aynı ritmi alkışla', 5500);
  }],
  ['Eser', async () => {
    await soyle(araSoz('A06-esere-gecis', 'A06b-esere-gecis-notr')); await sira('Eserinin adını söyle', '', 6000, [['bitti', 'Söyledim']]); await soyle('A07-esere-basla');
    const r = await sira('Eserini söyle', 'Yanlış yapsan da durma', ayar.kes === 'evet' ? 25000 : 0, [['bitti', 'Bitirdim']]); await soyle(r === 'sure' ? 'A08-eser-yeterli' : 'A09-eser-bitti');
  }],
  ['Ses genişliği', async () => {
    const d = [0, 2, 4, 5, 7, 5, 4, 2, 0]; await soyle('P08-ses-alistirmasi');
    for (let i = 0; i < 3; i++) { baslik('Ses genişliği', `${i + 1} / 3`); if (i === 1) await soyle('P09-yarim-ses'); hal('A-dinliyor', 'P-caliyor'); on('P'); yaz('Mikrofon kapalı', 'Dinle'); await cal(d.map((n, j) => [taban() + n + i, j, j === 8 ? 2 : .97]), .36, 1.1); await sira('Sıra sende', 'Duyduğun gibi, “na” ile', 5000, [['bitti', 'Bitirdim']]); }
    baslik('Ses genişliği', 'Eserinin başı'); await soyle('P10-daha-pesten'); await sira('Daha pesten söyle', 'Rahat ettiğin yerden başla', 0, [['bitti', 'Bitirdim']]);
  }],
  ['Kapanış', async () => { await soyle('A10-kapanis'); await dur(400); ozet(); }],
];

const X = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>';
function sahneKur() {
  Klip.sifirla(); tel.className = `tel ${ayar.boy === 'kucuk' ? 'kucuk ' : ''}${ayar.adlar === 'kapali' ? 'adsiz' : ''}`;
  tel.innerHTML = `<div class="ustserit"><button aria-label="Sınavdan çık">${X}</button><div><b></b><small></small></div></div><div class="oda"></div><div class="panel"><div class="kim"></div><div class="soz" aria-live="polite"></div><div class="bant"><canvas></canvas></div><div class="dug"></div></div>`;
  $('.ustserit button').onclick = () => baslat(0);
}
async function kapi() {
  const oda = $('.oda'); oda.innerHTML = `<div class="kapi-sahne">${Oda.kapi}</div>`; yaz('', 'Sıradaki aday sensin', Klip.yz() ? 'Sessiz bir yerde ayakta dur. Jüri üyeleri kurgusal, görüntüler yapay zekâ ile üretildi.' : 'Sessiz bir yerde ayakta dur. İçeride jüriden iki kişi var, ikisi de kurgusal.');
  await bekle([['gir', 'İçeri gir']]); await Ses.ac(); $('.kapi-sahne').classList.add('acildi'); yaz('', ''); await dur(AZ ? 100 : 950);
}
function ozet() {
  tel.classList.remove('sira'); const zor = new Set(), o = document.createElement('div'); o.className = 'ozet';
  o.innerHTML = `<h3>Sınavın bitti</h3><p>${tekrarSayisi ? `${tekrarSayisi} kez tekrar istedin. ` : ''}Bu bir puan değil. Zorlandığın bölümü işaretle.</p><ul>${BOLUM.slice(2, 8).map(([ad, , kapali], i) => { const y = yapilan.has(i + 2); return `<li><div>${ad}<small>${kapali ? 'Piyano kayıtları bekleniyor' : y ? 'Yapıldı' : 'Bu provada atlandı'}</small></div>${kapali || !y ? '' : `<button aria-pressed="false" data-ad="${ad}">Zorlandım</button>`}</li>`; }).join('')}</ul><p class="oneri" aria-live="polite"></p><button class="ana">Yeniden gir</button>`;
  o.onclick = (e) => { const b = e.target.closest('li button'); if (b) { const v = b.getAttribute('aria-pressed') !== 'true'; b.setAttribute('aria-pressed', v); v ? zor.add(b.dataset.ad) : zor.delete(b.dataset.ad); $('.oneri').textContent = zor.size ? `Yarınki çalışma: ${[...zor].join(', ')}.` : ''; } else if (e.target.closest('.ana')) baslat(0); };
  tel.append(o);
}

async function baslat(i) {
  ctl?.abort(); ctl = new AbortController(); const benim = ctl; Ses.kes(); window.speechSynthesis?.cancel(); await Klip.hazirla(); if (benim.signal.aborted) return;
  if (i <= 1) { tekrarSayisi = 0; yapilan = new Set(); } if (i) await Ses.ac(); if (benim.signal.aborted) return; sahneKur();
  try {
    for (let j = i; j < BOLUM.length; j++) {
      simdi = j; [...$('#bolumler').children].forEach((l, n) => n === j ? l.firstChild.setAttribute('aria-current', 'step') : l.firstChild.removeAttribute('aria-current'));
      baslik(j ? BOLUM[j][0] : 'Kapının önü'); if (j && !Klip.el.A) { $('.oda').replaceChildren(); Klip.kur($('.oda')); if (Klip.yz()) $('.oda').insertAdjacentHTML('beforeend', '<div class="yz">Yapay zekâ</div>'); hal('A-dinliyor', 'P-dinliyor'); on('A'); }
      await BOLUM[j][1](); yapilan.add(j);
    }
  } catch (e) { if (e !== DUR) throw e; }
}

// Nokta bandı: ışık = mikrofon açık. Gücü örnektir, doğru ya da yanlış söylemez.
function ciz(ms) {
  const c = $('.bant canvas'); if (c) {
    const W = c.clientWidth, H = c.clientHeight, o = Math.min(2, devicePixelRatio || 1); if (c.width !== Math.round(W * o)) c.width = Math.round(W * o); if (c.height !== Math.round(H * o)) c.height = Math.round(H * o);
    const g = c.getContext('2d'), t = ms / 1000, hedef = acikMik ? .45 + .4 * Math.sin(t * 2.1) * Math.sin(t * .83 + 1) : 0; duzey += (hedef - duzey) * .06; g.setTransform(o, 0, 0, o, 0, 0); g.clearRect(0, 0, W, H);
    if (acikMik || duzey > .02) { const n = 34, y0 = H / 2; g.fillStyle = '#FFE9F8'; for (let i = 0; i < n; i++) for (let s = -2; s <= 2; s++) { const u = (i + .5) / n, z = Math.sin(u * Math.PI), d = AZ ? 0 : Math.sin(u * 9 + t * 2.4 + s * .5) * 9 * duzey * z; g.globalAlpha = Math.min(1, (.18 + duzey) * z * (1 - Math.abs(s) * .22)); g.beginPath(); g.arc(u * W, y0 + s * 8 * (.5 + duzey) + d, 1.2 + 1.5 * duzey * z, 0, 7); g.fill(); } g.globalAlpha = 1; }
  } requestAnimationFrame(ciz);
}

function olcek() { const w = ayar.boy === 'kucuk' ? 320 : 390, h = ayar.boy === 'kucuk' ? 640 : 844, s = Math.min(1, Math.max(.62, (innerHeight - 40) / h), (document.documentElement.clientWidth - 28) / w); tel.style.transform = `scale(${s})`; $('#cerceve').style.cssText = `width:${w * s}px;height:${h * s}px`; }
$('#bolumler').innerHTML = BOLUM.map(([ad], i) => `<li><button data-i="${i}">${ad}</button></li>`).join('');
$('#bolumler').onclick = (e) => { const b = e.target.closest('button'); if (b) baslat(+b.dataset.i); };
$('#ayar').innerHTML = Object.entries(AYAR).map(([k, [ad, s]]) => `<div><span id="l-${k}">${ad}</span><div class="sec" role="group" aria-labelledby="l-${k}">${Object.entries(s).map(([v, y]) => `<button data-k="${k}" data-v="${v}" aria-pressed="${ayar[k] === v}">${y}</button>`).join('')}</div></div>`).join('');
$('#ayar').onclick = (e) => {
  const b = e.target.closest('button'); if (!b) return; ayar[b.dataset.k] = b.dataset.v; for (const x of b.parentElement.children) x.setAttribute('aria-pressed', x === b);
  tel.classList.toggle('kucuk', ayar.boy === 'kucuk'); tel.classList.toggle('adsiz', ayar.adlar === 'kapali'); olcek();
};
// Yalnız cihazdaki Türkçe ses; ağ üstünden okuyan sesler kullanılmaz.
function sesBul() { geciciSes = window.speechSynthesis?.getVoices().find(v => v.lang.startsWith('tr') && v.localService) || null; const b = $('[data-v=gecici]'); b.disabled = !geciciSes; b.title = geciciSes ? '' : 'Bu bilgisayarda Türkçe ses yok'; b.style.opacity = geciciSes ? 1 : .45; }
sesBul(); window.speechSynthesis?.addEventListener('voiceschanged', sesBul);
addEventListener('resize', olcek); olcek(); requestAnimationFrame(ciz); baslat(0).then(() => 0);
Klip.hazirla().then(() => { $('#klipSay').textContent = Klip.sayi() ? `Klasörde ${Klip.sayi()} dosya bulundu.` : 'Klasörde henüz klip yok; hepsi yer tutucu.'; });
