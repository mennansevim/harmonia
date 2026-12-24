#version 460 core
// The launch scene (ACILIS-01): the logo and the wordmark on the app's own
// pale blue wall, while daylight throws a four-part score across it. Fixed
// data is baked in assets/launch/; only the light is worked out here.
// Study: design-exports/acilis-logo-2026-12-24/tur17.html
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;
uniform float uTime;
uniform vec4 uEnter;  // when bass, tenor, alto and soprano come in
uniform vec4 uVoice;  // how far each has come in, 0..1
uniform float uSpeed;
uniform vec2 uSun;    // azimuth, elevation
uniform float uDrift;
uniform float uDim;
uniform float uDawn;
uniform float uZoom;
uniform float uStart;  // 0 = the plain native launch colour
uniform float uReveal; // 0..1, the app appears behind a soft edge
uniform vec3 uLight;
uniform vec3 uCanvas;
uniform sampler2D uSurface;
uniform sampler2D uNormals;
uniform sampler2D uMaterial;
uniform sampler2D uGlyphs;

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + 1.0), f.x), f.y);
}

float cloud(vec2 q, float open) {
  vec2 a = q * vec2(1.0, 1.7) + vec2(uTime * 0.13, 0.0);
  float n = noise(a * 1.5) * 0.50 + noise(a * 3.1 + 7.0) * 0.27 +
            noise(a * 6.3 + 3.0) * 0.14 + noise(a * 12.7) * 0.09;
  return smoothstep(0.88 - 0.80 * open, 1.32 - 0.80 * open, n + 0.14);
}

// The baked square: x 0..1, y 0..1.2.
bool baked(vec2 v) {
  return v.x > 0.0 && v.x < 1.0 && v.y > 0.0 && v.y < 1.2;
}
vec2 at(vec2 v) { return v / vec2(1.0, 1.2); }

float height(vec2 v) {
  return baked(v) ? texture(uNormals, at(v)).b * 0.08 : 0.0;
}

float sunlit(vec2 v, vec3 sun, float h, float jitter) {
  if (v.x < -0.5 || v.x > 1.5 || v.y < -0.5 || v.y > 1.7) return 1.0;
  float s = 1.0, from = h + 0.0012;
  vec2 d = normalize(sun.xy);
  float slope = sun.z / max(0.001, length(sun.xy));
  for (int i = 0; i < 24; i++) {
    float a = 0.46 * pow((float(i) + jitter) / 24.0, 1.6);
    float over = height(v + d * a) - from - a * slope;
    float soft = 0.135 * a + 0.0008;
    s = min(s, 1.0 - smoothstep(-soft, soft, over));
  }
  return s;
}

// A mark's shadow from the distance atlas: tile 0..2, one channel each.
float mark(float tile, vec3 channel, vec2 l, float soft) {
  vec2 out2 = max(abs(l) - 0.488, 0.0);
  if (out2.x + out2.y > 0.2) return 0.0;
  vec2 a = clamp(l + 0.5, 0.012, 0.988);
  float d = (dot(texture(uGlyphs, vec2((a.x + tile) / 3.0, a.y)).rgb, channel) -
             0.5) * 0.25 - length(out2);
  return smoothstep(-soft, soft, d);
}

float staff(vec2 w, float mid, float on) {
  const float gap = 0.047;
  float y = (w.y - mid) / gap;
  float line = (1.0 - smoothstep(0.03, 0.105, abs(y - floor(y + 0.5)))) *
               step(abs(y), 2.45) *
               (1.0 - smoothstep(1.35 * on - 0.25, 1.35 * on + 0.02, w.x));
  return 1.0 - 0.42 * line;
}

float head(vec2 w, float since, float j, float late, float mid, float step_,
           float up) {
  float a = smoothstep(0.0, 0.8, since * uSpeed - j * late + 0.35);
  if (a < 0.01) return 1.0;
  vec2 c = vec2(0.40 + 0.225 * j,
                mid + (4.0 - step_) * 0.0235 - (1.0 - a) * 0.05);
  vec2 l = (w - c) / 0.235 * up;
  return 1.0 -
         0.70 * a * mark(0.0, vec3(1.0, 0.0, 0.0), l + vec2(-0.085, 0.30), 0.022);
}

float voice(vec2 w, float since, float late, float mid, vec3 steps, float up) {
  return head(w, since, 0.0, late, mid, steps.x, up) *
         head(w, since, 1.0, late, mid, steps.y, up) *
         head(w, since, 2.0, late, mid, steps.z, up);
}

float letter(vec2 w, vec2 c, float tile, vec3 channel, float on) {
  return 1.0 - 0.62 * on * mark(tile, channel, (w - c) / 0.105, 0.035);
}

// How much daylight reaches the wall through the clouds and the score.
float score(vec2 h) {
  float bass = uVoice.x, tenor = uVoice.y, alto_ = uVoice.z, sop = uVoice.w;
  float all = dot(uVoice, vec4(0.25));
  vec2 q = vec2(0.94 * h.x + 0.18 * h.y + uDrift, -0.34 * h.x + 0.98 * h.y);
  float c = mix(cloud(q, 0.35 + all * 0.75), 1.0, 0.35) *
            smoothstep(0.0, 0.35, all + 0.12 * uDawn);
  vec2 w = vec2(0.990 * h.x + 0.03 * h.y - 0.01, -0.105 * h.x + h.y + 0.075);
  const float top = -0.105, low = 1.365;
  float up = max(sop, alto_), down = max(tenor, bass);
  if (w.y < 0.4) {
    c *= staff(w, top, up);
    c *= 1.0 - 0.62 * up *
         mark(0.0, vec3(0.0, 1.0, 0.0), (w - vec2(0.115, top + 0.02115)) / 0.376, 0.012);
    c *= voice(w, uTime - uEnter.w, 0.22, top, vec3(7.0, 8.0, 7.0), 1.0);
    c *= voice(w, uTime - uEnter.z, 0.40, top, vec3(5.0), -1.0);
    c *= letter(w, vec2(0.115, -0.355), 1.0, vec3(1.0, 0.0, 0.0), sop);
    c *= letter(w, vec2(0.115, 0.135), 1.0, vec3(0.0, 1.0, 0.0), alto_);
  } else if (w.y > 1.05) {
    c *= staff(w, low, down);
    c *= 1.0 - 0.62 * down *
         mark(0.0, vec3(0.0, 0.0, 1.0), (w - vec2(0.150, low - 0.01645)) / 0.17233, 0.026);
    c *= voice(w, uTime - uEnter.y, 0.40, low, vec3(7.0, 8.0, 7.0), 1.0);
    c *= voice(w, uTime - uEnter.x, 0.40, low, vec3(3.0, 6.0, 3.0), -1.0);
    c *= letter(w, vec2(0.150, 1.205), 1.0, vec3(0.0, 0.0, 1.0), tenor);
    c *= letter(w, vec2(0.150, 1.525), 2.0, vec3(1.0, 0.0, 0.0), bass);
  }
  return c;
}

void main() {
  vec2 px = FlutterFragCoord().xy;

  // The app comes in from the corner the light comes from.
  const vec2 sweep = vec2(0.4226, 0.9063);
  float along = dot(px - uSize * 0.5, sweep) / dot(uSize, sweep) + 0.5;
  float alpha = uReveal <= 0.0
      ? 1.0
      : clamp((along - (uReveal * 1.22 - 0.22)) / 0.22, 0.0, 1.0);
  if (alpha <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  // One unit is the scene's width on a tall phone; other shapes keep the
  // whole score in view and centred.
  float unit = min(uSize.x, uSize.y / 2.1667);
  vec2 p = (px - vec2((uSize.x - unit) * 0.5,
                      (uSize.y - unit * 2.1667) * 0.5)) / unit;
  vec2 v = (p - vec2(0.5, 1.0)) / uZoom + 0.5;
  float jitter = hash(px);

  vec3 wall = mix(vec3(0.858, 0.910, 1.0), vec3(0.953, 0.969, 0.988),
                  smoothstep(0.0, 0.55, px.y / uSize.y));
  vec3 base = wall, n = vec3(0.0, 0.0, 1.0);
  float shine = 0.0, word = 0.0, h = 0.0;
  if (baked(v)) {
    vec3 m = texture(uMaterial, at(v)).rgb, t = texture(uNormals, at(v)).rgb;
    shine = m.r;
    word = m.g;
    h = t.b * 0.08;
    // 128/255 is the flat wall; an 8-bit half is not exactly 0.5.
    n.xy = (t.rg - 0.50196) * 2.0;
    n.z = sqrt(max(0.0, 1.0 - dot(n.xy, n.xy)));
    base = texture(uSurface, at(v)).rgb * mix(wall * 1.05, vec3(1.0), m.b);
  }

  float ce = cos(uSun.y);
  vec3 sun = vec3(cos(uSun.x) * ce, sin(uSun.x) * ce, sin(uSun.y));
  float direct = sunlit(v, sun, h, jitter);
  float facing = clamp(dot(n, sun) / max(0.16, sun.z), 0.0, 1.6);
  float open = score(v - sun.xy / max(0.2, sun.z) * h);
  float lit = open * direct;

  // The letters' shaded side keeps their own warmth instead of going black.
  vec3 own = mix(vec3(0.68, 0.64, 0.62),
                 base / max(0.01, max(base.r, max(base.g, base.b))), 0.55);
  float x = facing < 1.0 ? smoothstep(-0.25, 1.0, facing)
                         : 1.0 + (facing - 1.0) * 0.22;
  vec3 tone = mix(vec3(1.0), mix(own, vec3(1.0), x), word);
  vec3 light = mix(uLight, vec3(dot(uLight, vec3(0.3, 0.6, 0.1)) * 1.02),
                   0.62 * word);
  vec3 c = base * mix(vec3(0.60, 0.585, 0.655) * uDim,
                      light * mix(mix(1.0, facing, 0.38), 1.0, word) * tone, lit);
  float gleam = max(0.0, dot(reflect(vec3(0.0, 0.0, -1.0), n), sun));
  c += shine * lit * uLight * (pow(gleam, 38.0) * 0.75 + pow(gleam, 7.0) * 0.07);

  c = mix(uCanvas, c, uStart);
  // A little grain keeps the soft gradients from banding.
  c += (hash(px + fract(uTime) * 91.0) - 0.5) * 0.012 * uStart;
  fragColor = vec4(clamp(c, 0.0, 1.0) * alpha, alpha);
}
