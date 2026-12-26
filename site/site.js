// Vocalart sitesi: ses ve sayfadaki küçük alıştırmalar.
// Hiçbir şey kaydedilmez, hiçbir yere gönderilmez, mikrofon açılmaz.
(function () {
  'use strict';
  var EN = document.documentElement.lang === 'en';
  function t(tr, en) { return EN ? en : tr; }
  function $(id) { return document.getElementById(id); }
  function rnd(n) { return Math.floor(Math.random() * n); }
  function pick(a) { return a[rnd(a.length)]; }
  function shuffle(a) { for (var i = a.length - 1; i > 0; i--) { var j = rnd(i + 1), x = a[i]; a[i] = a[j]; a[j] = x; } return a; }
  var make = window.VocalartScenes.make;

  /* ---- sound: synthesised here, no recordings ---- */
  var LEAD = .06, ctx = null, bus = null, live = [];
  function audio() {
    if (!ctx) {
      var C = window.AudioContext || window.webkitAudioContext; if (!C) return null;
      ctx = new C();
      var comp = ctx.createDynamicsCompressor(); comp.threshold.value = -16; comp.ratio.value = 4; comp.connect(ctx.destination);
      bus = ctx.createGain(); bus.gain.value = .9; bus.connect(comp);
      var len = Math.floor(ctx.sampleRate * 1.6), ir = ctx.createBuffer(2, len, ctx.sampleRate);
      for (var ch = 0; ch < 2; ch++) { var d = ir.getChannelData(ch); for (var i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 3.2); }
      var verb = ctx.createConvolver(), wet = ctx.createGain(); verb.buffer = ir; wet.gain.value = .22; bus.connect(verb); verb.connect(wet); wet.connect(comp);
      var sb = ctx.createBufferSource(); sb.buffer = ctx.createBuffer(1, 1, 22050); sb.connect(ctx.destination); sb.start(0); // iOS kilidi
    }
    if (ctx.state === 'suspended') ctx.resume();
    return ctx;
  }
  var PARTIALS = [[1, 1, 1], [2, .42, .7], [3, .2, .5], [4, .12, .38], [5, .06, .3], [6, .035, .24]];
  function tone(m, at, dur, vel) {
    var a = audio(); if (!a) return;
    var s = a.currentTime + LEAD + (at || 0), f0 = 440 * Math.pow(2, (m - 69) / 12), out = a.createGain(), lp = a.createBiquadFilter();
    dur = dur || 1.2; vel = vel || 1;
    lp.type = 'lowpass'; lp.Q.value = .4;
    lp.frequency.setValueAtTime(Math.min(9000, f0 * 9 * (.6 + vel * .4)), s);
    lp.frequency.exponentialRampToValueAtTime(Math.max(500, f0 * 2.2), s + dur);
    out.gain.value = .2 * vel; out.connect(lp); lp.connect(bus);
    PARTIALS.forEach(function (p, k) {
      [-1, 1].forEach(function (side) {
        var o = a.createOscillator(), g = a.createGain(), amp = p[1] * .5, decay = dur * p[2];
        o.frequency.value = f0 * p[0] * (1 + .0004 * p[0] * p[0]) * (1 + side * .0007);
        g.gain.setValueAtTime(.0001, s); g.gain.exponentialRampToValueAtTime(amp, s + .004 + k * .001);
        g.gain.exponentialRampToValueAtTime(amp * .35, s + .12 + decay * .12); g.gain.exponentialRampToValueAtTime(.0001, s + decay + .05);
        o.connect(g); g.connect(out); o.start(s); o.stop(s + dur + .2);
      });
    });
    live.push(out); if (live.length > 24) live.shift();
  }
  function hush() { live.forEach(function (g) { try { g.gain.setTargetAtTime(0, ctx.currentTime, .03); } catch (e) {} }); live = []; }

  // Aynı anda yalnız bir alıştırma çalar.
  var current = null;
  function takeStage(stop) { if (current && current !== stop) current(); hush(); current = stop; }

  var NAMES = EN ? ['C', 'C♯', 'D', 'D♯', 'E', 'F', 'F♯', 'G', 'G♯', 'A', 'A♯', 'B'] : ['Do', 'Do♯', 'Re', 'Re♯', 'Mi', 'Fa', 'Fa♯', 'Sol', 'Sol♯', 'La', 'La♯', 'Si'];
  function name(m) { return NAMES[m % 12]; }
  function half(n) { return n + t(' yarım ses', n === 1 ? ' semitone' : ' semitones'); }
  function label(b, s) { b.querySelector('span').textContent = s; }

  /* ---- listen-and-choose: balloons and lanterns share one flow ---- */
  function choiceGame(o) {
    var root = $(o.id), scene = make(o.id + '-scene', o.kind, { n: 2, pitch: [0, 0], result: null, steps: 0, labels: null });
    if (!root || !scene) return;
    var ask = root.querySelector('.ask'), play = root.querySelector('.play'), again = root.querySelector('.again'), box = root.querySelector('.answers');
    var q, state = 'idle', timer;
    function stop() { clearTimeout(timer); if (state === 'playing') { state = q.heard ? 'asking' : 'idle'; paint(); } scene.set({ sound: null }); }
    function paint() {
      label(play, state === 'playing' ? t('Çalıyor…', 'Playing…') : state === 'done' ? t('Sonraki', 'Next') : q.heard ? t('Tekrar dinle', 'Listen again') : t('Dinle', 'Listen'));
      play.disabled = state === 'playing'; play.dataset.icon = state === 'done' ? 'next' : 'sound'; again.hidden = state !== 'done';
      [].forEach.call(box.children, function (b) { b.disabled = !q.heard || state === 'done' || state === 'playing' && !q.heard; });
    }
    function sound() {
      takeStage(stop); q.notes.forEach(function (m, i) { tone(m, i * .8, 1.5); });
      scene.play([0, .8], 1.7, LEAD * 1000);
    }
    function listen() {
      state = 'playing'; sound(); paint();
      timer = setTimeout(function () { q.heard = true; state = 'asking'; ask.textContent = o.question; paint(); }, 1700);
    }
    function round() {
      q = o.round(); q.heard = false; state = 'idle';
      box.textContent = '';
      q.options.forEach(function (op) {
        var b = document.createElement('button'); b.type = 'button'; b.className = 'answer';
        b.innerHTML = (op.icon ? '<svg aria-hidden="true"><use href="#i-' + op.icon + '"/></svg>' : '') + '<span></span>'; label(b, op.text);
        b.addEventListener('click', function () { answer(op, b); }); b.op = op; box.appendChild(b);
      });
      scene.set({ result: null, pitch: [0, 0], labels: null, sound: null }); paint();
    }
    function answer(op, b) {
      if (state === 'done' || !q.heard) return;
      var right = op.value === q.value; clearTimeout(timer); state = 'done'; q.tries++;
      [].forEach.call(box.children, function (x) {
        if (x.op.value === q.value) { x.classList.add('right'); label(x, x.op.text); x.setAttribute('aria-label', x.op.text + t(', doğru cevap', ', correct answer')); }
        else if (x === b) { x.classList.add('wrong'); x.setAttribute('aria-label', x.op.text + t(', senin cevabın, yanlış', ', your answer, wrong')); }
      });
      var d = q.notes[1] - q.notes[0], h = Math.min(1, Math.abs(d) / (o.span || 5)); h = Math.max(.35, h) * (d < 0 ? -1 : 1);
      scene.set({ result: right ? 'right' : 'wrong', pitch: [-h, h], steps: Math.abs(d), labels: q.notes.map(name), sound: null }, 2500);
      ask.textContent = o.explain(q, right); paint(); play.focus({ preventScroll: true });
    }
    play.addEventListener('click', function () { if (state === 'done') { round(); } listen(); });
    again.addEventListener('click', sound);
    round();
  }

  choiceGame({
    id: 'direction', kind: 'balloons', question: t('İkinci ses daha tiz mi, daha pes mi?', 'Was the second sound higher or lower?'), span: 5,
    round: function () {
      var d = pick([2, 3, 4, 5]) * (Math.random() < .5 ? -1 : 1), a = 62 + rnd(6);
      return { notes: [a, a + d], value: d > 0 ? 'up' : 'down', options: [
        { value: 'up', icon: 'up', text: t('Daha tiz', 'Higher') }, { value: 'down', icon: 'down', text: t('Daha pes', 'Lower') }] };
    },
    explain: function (q, right) {
      var way = q.value === 'up' ? t('daha tiz', 'higher') : t('daha pes', 'lower'), d = half(Math.abs(q.notes[1] - q.notes[0]));
      return (right ? t('Doğru: ', 'Right: ') : t('Doğrusu: ', 'It was ')) + way + t('. Aralarında ' + d + ' var.', '. They are ' + d + ' apart.');
    }
  });

  var INTERVALS = [[2, t('Büyük ikili', 'Major second')], [4, t('Büyük üçlü', 'Major third')], [7, t('Tam beşli', 'Perfect fifth')], [12, t('Oktav', 'Octave')]];
  choiceGame({
    id: 'distance', kind: 'lanterns', question: t('Bu hangi aralık?', 'Which interval is this?'), span: 12,
    round: function () {
      var it = pick(INTERVALS), a = 57 + rnd(6);
      return { notes: [a, a + it[0]], value: it[0], options: INTERVALS.map(function (x) { return { value: x[0], text: x[1] }; }) };
    },
    explain: function (q, right) {
      var n = INTERVALS.filter(function (x) { return x[0] === q.value; })[0][1];
      return (right ? t('Doğru: ', 'Right: ') : t('Doğrusu: ', 'It was a ')) + (EN && !right ? n.toLowerCase() : n) + '. ' + name(q.notes[0]) + ' → ' + name(q.notes[1]) + ', ' + half(q.value) + '.';
    }
  });

  /* ---- rhythm: hear it, tap it back ---- */
  (function () {
    var root = $('rhythm'); if (!root) return;
    var BEAT = .62, SETS = [[1, 1, 1, 1], [1, 1, .5, .5, 1], [1, .5, .5, 1, 1], [.5, .5, 1, .5, .5, 1]], at = 0;
    var scene = make('rhythm-scene', 'jellies', { dur: SETS[0], turn: false, tapped: 0, tapAt: 0, verdict: null });
    var ask = root.querySelector('.ask'), play = root.querySelector('.play'), tap = root.querySelector('.tap'), timer, taps = [], state = 'idle';
    function onsets() { var s = 0; return SETS[at].map(function (d) { var o = s; s += d * BEAT; return o; }); }
    function stop() { clearTimeout(timer); if (state === 'playing' || state === 'turn') { state = 'idle'; paint(); } scene.set({ sound: null, turn: false }); }
    function paint() {
      label(play, state === 'playing' ? t('Çalıyor…', 'Playing…') : state === 'passed' ? t('Sonraki ritim', 'Next rhythm') : state === 'idle' ? t('Dinle', 'Listen') : t('Tekrar dinle', 'Listen again'));
      play.dataset.icon = state === 'passed' ? 'next' : 'sound'; play.disabled = state === 'playing'; tap.disabled = state !== 'turn';
    }
    function listen() {
      if (state === 'passed') at = (at + 1) % SETS.length;
      var on = onsets(), end = on[on.length - 1] + SETS[at][SETS[at].length - 1] * BEAT;
      takeStage(stop); state = 'playing'; taps = [];
      on.forEach(function (o, i) { tone(i ? 67 : 72, o, .5); });
      scene.set({ dur: SETS[at], turn: false, tapped: 0, verdict: null }); scene.play(on, end, LEAD * 1000);
      ask.textContent = t('Geniş jöle uzun, dar jöle kısa vuruş.', 'A wide jelly is a long beat, a narrow one is short.'); paint();
      timer = setTimeout(function () {
        state = 'turn'; scene.set({ sound: null, turn: true, tapped: 0, tapAt: performance.now() - 5000 });
        ask.textContent = t('Sıra sende: aynı ritmi dokun. Süre ilk dokunuşunla başlar.', 'Your turn: tap the same rhythm. Timing starts with your first tap.');
        paint(); tap.focus({ preventScroll: true });
      }, end * 1000 + 80);
    }
    function hit() {
      if (state !== 'turn') return;
      var n = performance.now(), on = onsets(); taps.push((n - (taps.first = taps.first || n)) / 1000);
      tone(67, 0, .35, .8); scene.set({ tapped: Math.min(taps.length, on.length), tapAt: n }, 900);
      clearTimeout(timer); timer = setTimeout(judge, taps.length >= on.length ? 480 : (on[on.length - 1] - taps[taps.length - 1] + .7) * 1000);
    }
    function judge() {
      var used = {}, marks = onsets().map(function (o) {
        var best = -1; taps.forEach(function (x, k) { if (!used[k] && Math.abs(x - o) <= .28 && (best < 0 || Math.abs(x - o) < Math.abs(taps[best] - o))) best = k; });
        if (best < 0) return 'miss'; used[best] = 1; var d = taps[best] - o;
        return Math.abs(d) <= .13 ? 'right' : d < 0 ? 'early' : 'late';
      });
      var n = marks.length, ok = marks.filter(function (m) { return m === 'right'; }).length, extra = taps.length - Object.keys(used).length;
      var parts = [t(n + ' vuruşun ' + ok + ' tanesi zamanında', ok + ' of ' + n + ' beats on time')];
      [['early', t('erken', 'early')], ['late', t('geç', 'late')], ['miss', t('eksik', 'missed')]].forEach(function (k) { var c = marks.filter(function (m) { return m === k[0]; }).length; if (c) parts.push(c + ' ' + k[1]); });
      if (extra) parts.push(extra + t(' fazla dokunuş', extra === 1 ? ' extra tap' : ' extra taps'));
      var pass = ok === n && !extra; state = pass ? 'passed' : 'tried';
      scene.set({ verdict: marks, turn: false, sound: null }, 1500);
      ask.textContent = (pass ? t('Ritmi yakaladın. ', 'You caught the rhythm. ') : '') + parts.join(', ') + '.'; paint(); play.focus({ preventScroll: true });
    }
    play.addEventListener('click', listen);
    tap.addEventListener('pointerdown', function (e) { e.preventDefault(); hit(); });
    tap.addEventListener('keydown', function (e) { if (e.key === ' ' || e.key === 'Enter') { e.preventDefault(); if (!e.repeat) hit(); } });
    $('rhythm-scene').addEventListener('pointerdown', hit);
    paint();
  })();

  /* ---- dictation: hear three notes, write them ---- */
  (function () {
    var root = $('dictation'); if (!root) return;
    var WHITE = [60, 62, 64, 65, 67, 69, 71, 72], keys = [].slice.call(root.querySelectorAll('.keys button'));
    var scene = make('dictation-scene', 'beads', { n: 3, pitch: [0, 0, 0], labels: ['', '', ''], result: null, next: -1, wrong: null });
    var ask = root.querySelector('.ask'), play = root.querySelector('.play'), tune, said, state = 'idle', timer;
    keys.forEach(function (k, i) { label(k, name(WHITE[i])); });
    function round() {
      var a = pick([2, 3, 4, 5]), b; do { b = Math.max(0, Math.min(7, a + pick([-3, -2, -1, 1, 2, 3]))); } while (b === a);
      tune = [60, WHITE[a - 1], WHITE[b]]; if (tune[1] === tune[2]) return round();
      said = [60]; state = 'idle'; scene.set({ pitch: [0, 0, 0], labels: [name(60), '', ''], result: null, wrong: null, next: -1, sound: null });
    }
    function paint() {
      label(play, state === 'playing' ? t('Çalıyor…', 'Playing…') : state === 'done' ? t('Yeni ezgi', 'New tune') : state === 'writing' ? t('Tekrar dinle', 'Listen again') : t('Dinle', 'Listen'));
      play.dataset.icon = state === 'done' ? 'next' : 'sound'; play.disabled = state === 'playing';
    }
    function stop() { clearTimeout(timer); if (state === 'playing') { state = 'idle'; paint(); } scene.set({ sound: null }); }
    function listen() {
      if (state === 'done') round();
      takeStage(stop); state = 'playing'; tune.forEach(function (m, i) { tone(m, i * .75, 1.3); }); scene.play([0, .75, 1.5], 2.4, LEAD * 1000); paint();
      timer = setTimeout(function () {
        state = 'writing'; scene.set({ sound: null, next: said.length }); paint();
        ask.textContent = t('İlk nota ' + name(60) + '. Öbür ikisini tuşlarla yaz.', 'The first note is ' + name(60) + '. Write the other two on the keys.');
      }, 2400);
    }
    keys.forEach(function (k, i) {
      k.addEventListener('click', function () {
        if (state === 'playing') return;
        tone(WHITE[i], 0, 1); k.classList.remove('hit'); void k.offsetWidth; k.classList.add('hit');
        if (state !== 'writing') return;
        said.push(WHITE[i]); var full = said.length === 3;
        scene.set({ labels: [0, 1, 2].map(function (q) { return said[q] ? name(said[q]) : ''; }), next: full ? -1 : said.length });
        if (full) { state = 'checking'; timer = setTimeout(check, 500); }
      });
    });
    function check() {
      var wrong = tune.map(function (m, i) { return m !== said[i]; }), any = wrong.some(Boolean), lo = Math.min.apply(0, tune), hi = Math.max.apply(0, tune);
      state = 'done'; scene.set({ result: any ? 'played' : 'right', wrong: wrong, labels: tune.map(name), pitch: tune.map(function (m) { return (m - lo) / (hi - lo) * 2 - 1; }) }, 2500);
      ask.textContent = any ? tune.map(function (m, i) { return wrong[i] ? t((i + 1) + '. nota ' + name(m) + ', sen ' + name(said[i]) + ' yazdın.', 'Note ' + (i + 1) + ' was ' + name(m) + '; you wrote ' + name(said[i]) + '.') : ''; }).filter(Boolean).join(' ')
        : t('Üçü de doğru. İp şimdi ezginin şeklinde.', 'All three are right. The string now has the shape of the tune.');
      paint();
    }
    play.addEventListener('click', listen); round(); paint();
  })();

  /* ---- singing: the stage darkens when it is your turn ---- */
  (function () {
    var root = $('voice'); if (!root) return;
    var scene = make('voice-scene', 'dots', { turn: 'rest' }), ask = root.querySelector('.ask'), play = root.querySelector('.play'), note = root.querySelector('.note'), timer, state = 'rest';
    var NOTES = [60, 62, 64, 65, 67], cur = 60;
    function go(s, words) { state = s; root.dataset.turn = s; scene.set({ turn: s }, 2600); if (words) ask.textContent = words; label(play, s === 'rest' ? t('Dinle ve söyle', 'Listen and sing') : t('Durdur', 'Stop')); play.dataset.icon = s === 'rest' ? 'sound' : 'stop'; }
    function stop() { clearTimeout(timer); hush(); go('rest', t('Piyanodan bir nota duy, aynı sesi söyle.', 'Hear one note, then sing the same one.')); }
    play.addEventListener('click', function () {
      if (state !== 'rest') return stop();
      cur = pick(NOTES.filter(function (n) { return n !== cur; })); takeStage(stop); note.textContent = name(cur); tone(cur, 0, 2.4);
      go('listen', t('Dinle, henüz söyleme.', 'Listen, don’t sing yet.'));
      timer = setTimeout(function () {
        go('sing', t('Şimdi söyle. Bu sayfada mikrofon açılmaz.', 'Now sing. This page never opens the microphone.'));
        timer = setTimeout(function () { stop(); }, 5000);
      }, 2300);
    });
    go('rest');
  })();

  /* ---- breath: in 4, hold 2, out 6 ---- */
  (function () {
    var root = $('breath'); if (!root) return;
    var scene = make('breath-scene', 'breath', { full: 0 }), num = root.querySelector('.count'), verb = root.querySelector('.verb'), btn = root.querySelector('.play'), bars = root.querySelectorAll('.phases i');
    var PHASES = [[4, t('Nefes al', 'Breathe in')], [2, t('Tut', 'Hold')], [6, t('Yavaşça ver', 'Breathe out')]], t0 = 0, raf = 0, shown = '';
    function ease(u) { return .5 - Math.cos(Math.PI * u) / 2; }
    function stop() { cancelAnimationFrame(raf); raf = 0; shown = ''; scene.set({ full: 0 }); num.textContent = ''; verb.textContent = t('Hazır olunca başla', 'Start when you are ready'); label(btn, t('Başla', 'Start')); btn.dataset.icon = 'play'; [].forEach.call(bars, function (b) { b.style.setProperty('--u', 0); }); }
    function step() {
      var s = (performance.now() - t0) / 1000, k = 0; if (s >= 36) { stop(); verb.textContent = t('Üç nefes tamam', 'Three breaths done'); return; }
      s %= 12; while (s >= PHASES[k][0]) { s -= PHASES[k][0]; k++; }
      var u = s / PHASES[k][0], word = PHASES[k][1], n = String(Math.ceil(PHASES[k][0] - s));
      scene.set({ full: k === 0 ? ease(u) : k === 1 ? 1 : 1 - ease(u) });
      num.textContent = n; if (word !== shown) verb.textContent = shown = word;
      [].forEach.call(bars, function (b, i) { b.style.setProperty('--u', i < k ? 1 : i === k ? u : 0); });
      raf = requestAnimationFrame(step);
    }
    btn.addEventListener('click', function () {
      if (raf) return stop();
      takeStage(stop); t0 = performance.now(); label(btn, t('Durdur', 'Stop')); btn.dataset.icon = 'stop'; step();
    });
  })();

  /* ---- programme: seventeen steps, one scale ---- */
  (function () {
    var root = $('stair'); if (!root) return;
    var out = $('stair-name'), steps = [].slice.call(root.children), SCALE = [0, 2, 4, 5, 7, 9, 11];
    function show(b, sound) {
      steps.forEach(function (x) { x.classList.toggle('on', x === b); x.setAttribute('aria-pressed', x === b); });
      out.textContent = b.getAttribute('aria-label'); var i = steps.indexOf(b);
      if (sound) { takeStage(null); tone(48 + 12 * Math.floor(i / 7) + SCALE[i % 7], 0, 1); }
    }
    steps.forEach(function (b, i) {
      b.addEventListener('click', function () { show(b, true); });
      b.addEventListener('keydown', function (e) { var n = e.key === 'ArrowRight' ? i + 1 : e.key === 'ArrowLeft' ? i - 1 : -1; if (steps[n]) { e.preventDefault(); steps[n].focus(); show(steps[n], true); } });
    });
  })();

  /* ---- choir: four parts, one chord ---- */
  (function () {
    var root = $('choir'); if (!root) return;
    var NOTE = { s: 72, a: 67, t: 64, b: 48 }, out = root.querySelector('.ask'), btns = [].slice.call(root.querySelectorAll('.parts button')), on = {};
    btns.forEach(function (b) {
      b.addEventListener('click', function () {
        var p = b.dataset.part, was = Object.keys(on).filter(function (k) { return on[k]; }).length === 4; if (was) on = {}; on[p] = true; takeStage(null);
        btns.forEach(function (x) { x.setAttribute('aria-pressed', !!on[x.dataset.part]); });
        [].forEach.call(root.querySelectorAll('.arc g'), function (g) { g.classList.toggle('on', !!on[g.dataset.part]); });
        var in_ = Object.keys(on); in_.forEach(function (k) { tone(NOTE[k], 0, 2.2, .75); });
        out.textContent = in_.length === 4 ? t('Dört parti birlikte: Do majör.', 'All four parts together: C major.') : t(b.textContent.trim() + ' ' + name(NOTE[p]) + ' söylüyor. ' + (4 - in_.length) + ' parti kaldı.', b.textContent.trim() + ' sings ' + name(NOTE[p]) + '. ' + (4 - in_.length) + (in_.length === 3 ? ' part' : ' parts') + ' to go.');
      });
    });
  })();

  /* ---- copy the address where no mail app is set up ---- */
  [].forEach.call(document.querySelectorAll('.copy'), function (b) {
    b.hidden = !navigator.clipboard;
    b.addEventListener('click', function () {
      navigator.clipboard.writeText('destek@vocalart.app').then(function () { label(b, t('Kopyalandı', 'Copied')); setTimeout(function () { label(b, t('Adresi kopyala', 'Copy the address')); }, 2000); });
    });
  });
})();
