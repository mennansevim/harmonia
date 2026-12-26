// Vocalart sahneleri: her çalışma ailesi kendi nesnesiyle.
// Uygulamadaki kural burada da geçerli: cevaptan önce bütün nesneler aynı
// boyda ve aynı yükseklikte durur; perde ancak cevaptan sonra görünür.
(function () {
  'use strict';
  var TAU = Math.PI * 2, FACE = '#121F3D', MINT = '#5FF0C0', HONEY = '#FFD27A', ICE = 'rgba(222,232,250,.84)';
  var still = matchMedia('(prefers-reduced-motion: reduce)');
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
  function now() { return performance.now(); }

  /* ---- drawing helpers ---- */
  function disc(c, x, y, r, fill) { c.fillStyle = fill; c.beginPath(); c.arc(x, y, Math.max(0, r), 0, TAU); c.fill(); }
  function line(c, color, w, pts) {
    c.strokeStyle = color; c.lineWidth = w; c.lineCap = c.lineJoin = 'round';
    c.beginPath(); pts.forEach(function (p, i) { c[i ? 'lineTo' : 'moveTo'](p[0], p[1]); }); c.stroke();
  }
  function gleam(c, x, y, w, h) { c.fillStyle = 'rgba(255,255,255,.65)'; c.beginPath(); c.roundRect(x, y, w, h, w / 2); c.fill(); }
  function face(c, x, y, k, i, singing, happy) {
    var blink = !still.matches && (now() / 1e3 * .7 + i * 1.7) % 4 < .09;
    c.strokeStyle = FACE; c.lineWidth = 2.6 * k; c.lineCap = 'round';
    [-1, 1].forEach(function (s) {
      if (happy || blink) { c.beginPath(); c.arc(x + s * 10 * k, y + 2 * k, 3.6 * k, Math.PI, TAU); c.stroke(); }
      else disc(c, x + s * 10 * k, y, 3.2 * k, FACE);
    });
    c.beginPath();
    if (singing) { c.fillStyle = FACE; c.ellipse(x, y + 11 * k, 4 * k, 5 * k, 0, 0, TAU); c.fill(); }
    else { c.arc(x, y + 7 * k, 5 * k, .2, Math.PI - .2); c.stroke(); }
  }
  function ripple(c, x, y, r, t) {
    if (still.matches || t > .7) return;
    c.strokeStyle = 'rgba(255,255,255,' + (.55 * (1 - t / .7)) + ')'; c.lineWidth = 3;
    c.beginPath(); c.arc(x, y, r * (1.15 + t * .9), 0, TAU); c.stroke();
  }
  function text(c, s, x, y, size, color, family) {
    c.fillStyle = color; c.textAlign = 'center'; c.textBaseline = 'middle';
    c.font = (family ? '800 ' : '600 ') + size + 'px ' + (family || 'Inter') + ', sans-serif'; c.fillText(s, x, y);
  }
  function mark(c, x, y, kind) {
    disc(c, x, y, 12, kind === 'miss' ? 'rgba(255,255,255,.28)' : '#fff');
    var ink = kind === 'right' ? '#1E7A4F' : kind === 'miss' ? '#fff' : '#8A6400';
    if (kind === 'right') line(c, ink, 2.6, [[x - 5, y + .5], [x - 1.5, y + 4], [x + 5, y - 3.5]]);
    else if (kind === 'miss') line(c, ink, 2.6, [[x - 4, y], [x + 4, y]]);
    else { var s = kind === 'early' ? -1 : 1; line(c, ink, 2.6, [[x - 5 * s, y], [x + 5 * s, y]]); line(c, ink, 2.6, [[x + s, y - 4], [x + 5 * s, y], [x + s, y + 4]]); }
  }

  /* ---- one loop for every scene in view ---- */
  var all = [], running = false;
  var seen = new IntersectionObserver(function (es) {
    es.forEach(function (e) { all.forEach(function (s) { if (s.el === e.target) s.visible = e.isIntersecting; }); });
    kick();
  });
  function kick() { if (!running) { running = true; requestAnimationFrame(frame); } }
  function frame() {
    var t = now(), more = false;
    all.forEach(function (s) {
      if (!s.visible || document.hidden) return;
      // Hareketi azalt açıkken yalnız bir şey değişince çizilir.
      if (still.matches && t > s.awake) return;
      more = true; s.render(t);
    });
    if (more) requestAnimationFrame(frame); else running = false;
  }
  document.addEventListener('visibilitychange', kick);
  still.addEventListener('change', function () { all.forEach(function (s) { s.wake(); }); });

  function Scene(el, draw, state) {
    var self = this; this.el = el; this.c = el.getContext('2d'); this.draw = draw; this.d = state;
    this.springs = []; this.last = now(); this.awake = 0; this.visible = true; this.d.sound = null;
    all.push(this); seen.observe(el);
    new ResizeObserver(function () { self.fit(); }).observe(el); this.fit();
  }
  Scene.prototype.fit = function () {
    var r = this.el.getBoundingClientRect(), q = Math.min(2, devicePixelRatio || 1);
    this.w = r.width; this.h = r.height; this.q = q;
    this.el.width = Math.round(r.width * q); this.el.height = Math.round(r.height * q);
    var css = getComputedStyle(this.el); this.deep = css.getPropertyValue('--deep').trim() || '#234';
    this.wake(); if (this.w) this.render(now());
  };
  Scene.prototype.wake = function (ms) { this.awake = Math.max(this.awake, now() + (ms || 400)); kick(); };
  Scene.prototype.set = function (patch, ms) { for (var k in patch) this.d[k] = patch[k]; this.wake(ms); };
  // Çalan sesin saati: hangi nesne, kaç saniyedir çalıyor.
  Scene.prototype.play = function (onsets, seconds, lead) {
    this.set({ sound: { t0: now() + (lead || 0), on: onsets, end: seconds } }, seconds * 1000 + 600);
  };
  Scene.prototype.render = function (t) {
    var c = this.c, dt = Math.min(.04, (t - this.last) / 1e3); this.last = t;
    c.setTransform(this.q, 0, 0, this.q, 0, 0); c.clearRect(0, 0, this.w, this.h);
    var s = this.d.sound, at = s ? (t - s.t0) / 1e3 : -1, i = -1;
    if (s && at >= 0 && at < s.end) s.on.forEach(function (o, k) { if (o != null && at >= o) i = k; });
    this.on = i; this.since = i < 0 ? 9 : at - s.on[i]; this.at = at; this.dt = dt;
    this.draw(c, this.w, this.h, this.d, this);
  };
  // Cevaptan sonra 0'dan 1'e yaylanan yükseliş.
  Scene.prototype.rise = function (i, to) {
    var o = this.springs[i] || (this.springs[i] = { v: 0, h: 0 });
    if (still.matches) { o.v = to; o.h = 0; return to; }
    o.h += ((to - o.v) * 120 - o.h * 14) * this.dt; o.v += o.h * this.dt; return o.v;
  };
  function body(d, s, i) {
    if (d.result === 'right') return MINT;
    return d.result || s.on === i ? '#fff' : ICE;
  }

  /* ---- balloons: which way? ---- */
  function balloons(c, W, H, d, s) {
    var n = d.n, r = clamp(Math.min(W / n * .27, H * .15), 20, 74), t = still.matches ? 0 : now() / 1e3;
    for (var i = 0; i < n; i++) {
      var x0 = W * (.5 + (i - (n - 1) / 2) * Math.min(.42, 1 / n)), up = s.rise(i, d.result ? 1 : 0), on = s.on === i;
      var room = Math.max(0, H * .5 - r * 1.35), y = H * .46 - d.pitch[i] * room * .8 * up + Math.sin(t * 1.3 + i * 2) * 4 * (t ? 1 : 0);
      var x = x0 + (t ? Math.sin(t * .8 + i) * 4 : 0), k = on ? 1 + .1 * Math.exp(-s.since * 4) : 1;
      c.strokeStyle = 'rgba(255,255,255,.6)'; c.lineWidth = 2.5; c.beginPath(); c.moveTo(x, y + r * 1.15);
      c.quadraticCurveTo(x0 + (on && t ? Math.sin(t * 18) * 5 : 12), (y + H) / 2, x0, H); c.stroke();
      if (on) ripple(c, x, y, r, s.since);
      c.fillStyle = body(d, s, i); c.beginPath(); c.ellipse(x, y, r * .95 * k, r * 1.12 * k, 0, 0, TAU); c.fill();
      c.beginPath(); c.moveTo(x - r * .16, y + r * 1.28 * k); c.lineTo(x + r * .16, y + r * 1.28 * k); c.lineTo(x, y + r * 1.04 * k); c.fill();
      gleam(c, x - r * .66, y - r * .42, r * .13, r * .42); face(c, x, y - 1, r / 32, i, on, d.result === 'right');
    }
  }

  /* ---- lanterns: how far? ---- */
  function lanterns(c, W, H, d, s) {
    var g = 38, base = H - g, r = clamp(Math.min(W * .13, base * .14), 24, 52), t = still.matches ? 0 : now() / 1e3, at = [];
    c.fillStyle = s.deep; c.fillRect(0, base, W, g + 1);
    line(c, 'rgba(255,255,255,.4)', 3, [[W * .06, 14], [W * .94, 14]]);
    for (var i = 0; i < 2; i++) {
      var up = s.rise(i, d.result ? 1 : 0), on = s.on === i, x0 = W * (i ? .72 : .28);
      var room = Math.max(0, base * .5 - r * 1.5), y = base * .56 - d.pitch[i] * room * .8 * up;
      var a = t ? Math.sin(t * 1.1 + i) * .02 + (on ? Math.sin(s.since * 11) * .07 * Math.exp(-s.since * 2) : 0) : 0, x = x0 + Math.sin(a) * (y - 14);
      line(c, 'rgba(255,255,255,.6)', 2.5, [[x0, 14], [x, y - r]]); at.push([x, y]);
      if (on) { c.globalAlpha = .2; disc(c, x, y, r * 1.6, '#fff'); c.globalAlpha = 1; }
      c.fillStyle = body(d, s, i); c.beginPath(); c.roundRect(x - r, y - r * .95, r * 2, r * 2.05, r * .72); c.fill();
      c.fillStyle = s.deep; c.beginPath(); c.roundRect(x - r * .5, y - r * 1.1, r, r * .28, 5); c.fill();
      gleam(c, x - r * .72, y - r * .4, r * .13, r * .5); face(c, x, y + 1, r / 30, i, on, d.result === 'right');
      if (d.result && d.labels) text(c, d.labels[i], x0, base + g / 2 + 1, 16, '#fff');
    }
    // Aradaki her nokta bir yarım ses.
    if (d.result) for (var q = 1; q < d.steps; q++) {
      var u = .2 + .6 * q / d.steps; disc(c, at[0][0] + (at[1][0] - at[0][0]) * u, at[0][1] + (at[1][1] - at[0][1]) * u, 4, '#fff');
    }
  }

  /* ---- beads on a string: write the tune ---- */
  function beads(c, W, H, d, s) {
    var n = d.n, r = clamp(Math.min(W / n * .22, H * .16), 24, 46), t = still.matches ? 0 : now() / 1e3, p = [];
    for (var i = 0; i < n; i++) {
      var up = s.rise(i, d.result ? 1 : 0), on = s.on === i;
      var hop = on && t ? -Math.abs(Math.sin(Math.min(1, s.since / .3) * Math.PI)) * 12 : 0;
      p.push([W * (.5 + (i - (n - 1) / 2) * .3), H * .5 - d.pitch[i] * (H * .5 - r - 14) * up + hop + (d.result ? 0 : 6 * Math.sin(i / (n - 1) * Math.PI)), on]);
    }
    line(c, 'rgba(255,255,255,.55)', 3, [[0, H * .5]].concat(p, [[W, H * .5]]));
    p.forEach(function (q, i) {
      var bad = d.result && d.wrong && d.wrong[i];
      if (q[2]) ripple(c, q[0], q[1], r, s.since);
      if (d.next === i && !d.result) { c.strokeStyle = '#fff'; c.lineWidth = 3; c.setLineDash([5, 7]); c.beginPath(); c.arc(q[0], q[1], r + 7, 0, TAU); c.stroke(); c.setLineDash([]); }
      disc(c, q[0], q[1], r * (q[2] ? 1.07 : 1), bad ? HONEY : d.labels[i] && !d.result ? '#fff' : body(d, s, i));
      gleam(c, q[0] - r * .7, q[1] - r * .4, r * .13, r * .46);
      if (d.labels[i]) text(c, d.labels[i], q[0], q[1] + 1, r * .74, FACE, 'Manrope'); else face(c, q[0], q[1], r / 30, i, q[2], false);
    });
  }

  /* ---- jellies: the rhythm ---- */
  // d: {dur[], turn, tapped, tapAt, verdict[]}
  function jellies(c, W, H, d, s) {
    var g = 44, base = H - g, n = d.dur.length, total = d.dur.reduce(function (a, b) { return a + b; }, 0);
    var span = Math.min(W * .94, 1080), left = (W - span) / 2, gap = Math.min(12, W * .012), t = now() / 1e3;
    var h0 = Math.min(base * .5, 190), R = clamp(base * .075, 13, 24), xs = [], x = left, active = d.turn ? d.tapped - 1 : s.on;
    var since = d.turn ? (now() - d.tapAt) / 1e3 : s.since;
    c.fillStyle = s.deep; c.fillRect(0, base, W, g + 1);
    d.dur.forEach(function (u, i) {
      var w = u / total * span - gap, on = i === active && since < 1.2, v = d.verdict && d.verdict[i];
      var z = on && !still.matches ? -.2 * Math.exp(-since * 7) * Math.cos(since * 22) : 0, h = h0 * (v === 'right' && i % 2 === 0 ? 1.06 : 1) * (1 + z);
      var bx = x + gap / 2 + z * 10, bw = w - z * 20, r = Math.min(34, w * .3);
      c.fillStyle = v === 'right' ? MINT : v === 'miss' ? 'rgba(222,232,250,.3)' : v ? HONEY : i <= active ? '#fff' : ICE;
      c.beginPath(); c.roundRect(bx, base - h, bw, h, [r, r, 8, 8]); c.fill();
      if (w > 30) gleam(c, bx + Math.min(14, w * .13), base - h + r * .8, 6, Math.min(34, h * .2));
      face(c, x + gap / 2 + w / 2, base - h * .62, clamp(Math.min(w / 52, h / 110), .5, 1.5), i, on && since < .35, v === 'right');
      if (v) mark(c, x + gap / 2 + w / 2, base + g / 2, v);
      xs.push(x + gap / 2 + w / 2); x += u / total * span;
    });
    var px = xs[0], hop = 0, sound = s.d.sound;
    if (active < 0 || (d.turn && since > 1.2)) { px = xs[Math.max(0, active)]; hop = still.matches ? 0 : Math.abs(Math.sin(t * 2.6)) * 26; }
    else if (!d.turn && sound.on[active + 1] != null && !still.matches) {
      var L = sound.on[active + 1] - sound.on[active], u = clamp(since / L, 0, 1);
      px = xs[active] + (xs[active + 1] - xs[active]) * u; hop = 4 * u * (1 - u) * (34 + L * 90);
    } else px = xs[active];
    if (d.verdict) { px = xs[0]; hop = 0; }
    var py = base - h0 * (d.verdict && d.verdict[0] === 'right' ? 1.06 : 1) - hop - R;
    disc(c, px, py, R, '#fff'); disc(c, px - R * .3, py - R * .3, R * .26, '#DCE9FF');
  }

  /* ---- dots: your turn to sing ---- */
  var N = 340, cloud = [];
  for (var i = 0; i < N; i++) { var yy = 1 - 2 * (i + .5) / N, rr = Math.sqrt(1 - yy * yy), an = i * 2.39996; cloud.push([Math.cos(an) * rr, yy, Math.sin(an) * rr, ((i * 7919) % N) / N]); }
  function dots(c, W, H, d, s) {
    var to = d.turn === 'rest' ? 0 : 1, sp = d.turn === 'listen' ? 1.8 : .5;
    s.g = still.matches ? to : clamp((s.g || 0) + (to ? 1 : -1) * s.dt / sp, 0, 1);
    s.l = still.matches ? (d.turn === 'sing' ? 1 : 0) : clamp((s.l || 0) + (d.turn === 'sing' ? s.dt / .3 : -s.dt / .4), 0, 1);
    var col = Math.ceil(Math.sqrt(N * W / H)), row = Math.ceil(N / col), R = Math.min(W, H) * .4, a = still.matches ? .4 : now() / 1e3 * .35, cx = W / 2, cy = H / 2;
    if (s.l) { var gl = c.createRadialGradient(cx, cy, 0, cx, cy, R * 1.25); gl.addColorStop(0, 'rgba(242,127,210,' + .34 * s.l + ')'); gl.addColorStop(1, 'rgba(242,127,210,0)'); c.fillStyle = gl; c.fillRect(0, 0, W, H); }
    c.fillStyle = '#FFE9F8';
    cloud.forEach(function (p, i) {
      var e = clamp((s.g * 1.5 - p[3] * .5), 0, 1); e = e * e * (3 - 2 * e);
      var gx = (i % col + .5) / col * W, gy = (Math.floor(i / col) + .5) / row * H, sx = p[0] * Math.cos(a) + p[2] * Math.sin(a), sz = p[2] * Math.cos(a) - p[0] * Math.sin(a);
      var X = cx + sx * R, Y = cy + p[1] * R, x = gx + (X - gx) * e, y = gy + (Y - gy) * e, mid = Math.hypot(x - cx, y - cy) / R;
      c.globalAlpha = (.42 + (.35 + .3 * sz + .3 * s.l) * e) * clamp((mid - .28) * 3, .08, 1);
      c.beginPath(); c.arc(x, y, 1.5 + (1 + sz) * .7 * e, 0, TAU); c.fill();
    });
    c.globalAlpha = 1;
  }

  /* ---- breath: the ring grows and shrinks ---- */
  var ring = []; for (i = 0; i < 520; i++) ring.push([Math.random() * TAU, (Math.random() + Math.random() + Math.random()) / 1.5 - 1, .8 + Math.random() * 2, Math.random()]);
  function breath(c, W, H, d) {
    var R = Math.min(W, H) * .5, r = R * (.6 + .28 * d.full), t = still.matches ? 0 : now() / 1e3 * .12;
    ring.forEach(function (p) {
      var a = p[0] + t * (.6 + p[3] * .6), q = r + p[1] * R * .13;
      c.globalAlpha = .25 + .55 * p[3]; disc(c, W / 2 + Math.cos(a) * q, H / 2 + Math.sin(a) * q, p[2], p[3] > .8 ? '#121F3D' : p[3] > .4 ? '#3A6CC4' : '#7CA0E2');
    });
    c.globalAlpha = 1;
  }

  window.VocalartScenes = {
    make: function (id, kind, state) {
      var el = document.getElementById(id); if (!el || !el.getContext) return null;
      return new Scene(el, { balloons: balloons, lanterns: lanterns, beads: beads, jellies: jellies, dots: dots, breath: breath }[kind], state);
    }
  };
  if (document.fonts) document.fonts.ready.then(function () { all.forEach(function (s) { s.wake(); }); });
})();
