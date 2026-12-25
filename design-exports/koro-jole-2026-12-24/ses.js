// Yalnız kullanıcının kendi piyano kayıtlarını çalar. Ses üretmez, iki notayı üst üste bindirmez.
const Ses = (() => {
  let ac = null, yuk = null, sesli = false; const kap = {};
  const AD = { 0: 'C', 2: 'D', 4: 'E', 5: 'F', 7: 'G', 9: 'A', 11: 'B' }, kayit = (m) => AD[m % 12] && KAYIT[AD[m % 12] + (Math.floor(m / 12) - 1)] ? AD[m % 12] + (Math.floor(m / 12) - 1) : null;
  // Uygulamadaki kural: siyah tuş, komşu kaydın yarım ses kaydırılmışıdır.
  const kaynak = (m) => { for (const k of [0, -1, 1]) { const ad = kayit(m - k); if (ad) return [ad, 2 ** (k / 12)]; } return null; };
  async function coz(ad) {
    const s = atob(KAYIT[ad]), u = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i);
    const b = await ac.decodeAudioData(u.buffer), d = b.getChannelData(0); let tepe = 0; for (const v of d) tepe = Math.max(tepe, Math.abs(v));
    let bas = 0; while (bas < d.length && Math.abs(d[bas]) < tepe * .04) bas++;
    let e = 0; const n = Math.floor(b.sampleRate * .7); for (let i = bas; i < bas + n && i < d.length; i++) e += d[i] * d[i];
    kap[ad] = { b, bas: Math.max(0, bas / b.sampleRate - .004), kazanc: Math.min(1 / tepe, .13 / Math.sqrt(e / n)) };
  }
  let kanal = null;
  return {
    async ac() { try { ac ||= new (window.AudioContext || window.webkitAudioContext)({ latencyHint: 'interactive' }); if (ac.state !== 'running') await Promise.race([ac.resume(), new Promise(r => setTimeout(r, 500))]); await (yuk ||= Promise.all(Object.keys(KAYIT).map(coz))); sesli = ac.state === 'running'; } catch { sesli = false; } return sesli; },
    saat: () => sesli ? ac.currentTime - Math.min(.25, ac.outputLatency || ac.baseLatency || 0) : performance.now() / 1e3,
    ham: () => sesli ? ac.currentTime : performance.now() / 1e3,
    kes() { if (!kanal) return; const k = kanal; kanal = null; try { k.gain.setTargetAtTime(0, ac.currentTime, .03); setTimeout(() => k.disconnect(), 250); } catch { } },
    cal(m, t, sure, g = 1) {
      if (!sesli) return; const k = kaynak(m); if (!k) return; const o = kap[k[0]]; if (!o) return;
      if (!kanal) { kanal = ac.createGain(); kanal.connect(ac.destination); }
      const s = ac.createBufferSource(), v = ac.createGain(), bas = Math.max(ac.currentTime + .005, t); s.buffer = o.b; s.playbackRate.value = k[1];
      v.gain.setValueAtTime(o.kazanc * g, bas); v.gain.setValueAtTime(o.kazanc * g, bas + Math.max(.05, sure - .08)); v.gain.linearRampToValueAtTime(0, bas + sure + .06);
      s.connect(v).connect(kanal); s.start(bas, o.bas); s.stop(bas + sure + .1);
    },
  };
})();
