// Klip yuvaları. klipler/ klasöründe dosya varsa o oynar, yoksa oda.js'teki yer tutucu görünür.
const Klip = (() => {
  const blob = {}, durgun = {}; let hazir = null;
  async function bul() { // geliştirme sunucusu klasör listesi verir; vermezse yer tutucuyla sürer
    try {
      const h = await (await fetch('klipler/', { cache: 'no-store' })).text(), ad = [...new DOMParser().parseFromString(h, 'text/html').querySelectorAll('a')].map(a => decodeURIComponent(a.getAttribute('href') || ''));
      await Promise.all(ad.map(async (d) => {
        const m = d.match(/^([^/]+)\.(mp4|webm|mov|png|jpe?g|webp)$/i); if (!m) return;
        const video = /mp4|webm|mov/i.test(m[2]); if (video ? !(SOZ[m[1]] || DONGU[m[1]]) : !KISI[m[1]]) return;
        const u = URL.createObjectURL(await (await fetch('klipler/' + encodeURIComponent(d), { cache: 'no-store' })).blob()); (video ? blob : durgun)[m[1]] = u;
      }));
    } catch { }
  }
  const el = {}; // A, P → { kok, yer, et, video }
  function kur(oda) {
    for (const k of ['A', 'P']) {
      const kok = document.createElement('div'); kok.className = 'kisi ' + k; kok.innerHTML = durgun[k] ? `<img src="${durgun[k]}" alt="">` : Oda[k];
      const et = document.createElement('div'); et.className = 'et'; kok.append(et); oda.append(kok); el[k] = { kok, et, video: null };
    }
  }
  const birak = (e, v) => { if (!v) return; v.classList.remove('acik'); v.pause(); setTimeout(() => v.remove(), 220); if (e.video === v) e.video = null; };
  // Bir klibi göster. Dönen söz: klip varsa videonun bitişi, yoksa null.
  function goster(k, id) {
    const e = el[k], soz = !!SOZ[id]; if (!e) return null; if (e.id === id && !soz) return null; e.id = id;
    e.kok.dataset.hal = soz ? 'konusuyor' : id;
    e.et.innerHTML = `<b>${id}</b>${soz ? 'konuşma · yaklaşık ' + String(sozSuresi(id)).replace('.', ',') + ' sn' : DONGU[id][0] + ' · döngü'}`;
    const eski = e.video; if (!blob[id]) { birak(e, eski); return null; }
    const v = document.createElement('video'); v.src = blob[id]; v.playsInline = true; v.loop = !soz; v.muted = !soz; v.preload = 'auto'; e.kok.insertBefore(v, e.et); e.video = v;
    v.oncanplay = () => { v.classList.add('acik'); if (eski) birak(e, eski); };
    const bitti = new Promise(r => { v.onended = () => r(); v.onerror = () => { if (e.video === v) e.video = null; v.remove(); r(); }; });
    v.play().catch(() => v.onerror()); return soz ? bitti : null;
  }
  return { hazirla: () => hazir ||= bul(), kur, goster, el, sifirla() { for (const k in el) { el[k].video?.pause(); delete el[k]; } }, sayi: () => Object.keys(blob).length + Object.keys(durgun).length, var: (id) => !!blob[id], yz: () => Object.keys(blob).length + Object.keys(durgun).length > 0 };
})();
