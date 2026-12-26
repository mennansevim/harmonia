#!/usr/bin/env python3
"""vocalart.app ana sayfasını tek kaynaktan iki dile yazar.

    python3 -I tool/site/build.py          site/index.html, en.html, 404.html, destek.html, support.html
    python3 -I tool/site/build.py --check  yalnız dosyaların güncel olduğunu denetler

Kaynakta `[[Türkçe||English]]` çifti hangi dil yazılıyorsa ona dönüşür.
gizlilik.html, privacy.html, drive.html ve veli-onayi.html elle tutulur.
"""
import hashlib, math, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SITE = HERE.parent.parent / "site"

# lib/trainer/domain/learning_package.dart içindeki adlar.
PACKS = [
    (("Müziğe Başlangıç", "Music Basics"), [("Yön ve vuruş", "Direction and beat"), ("Kısa motifler", "Short motifs")]),
    (("Adımlar ve Atlamalar", "Steps and Leaps"), [("Tam ses, yarım ses", "Whole step, half step"), ("Üçlüler", "Thirds"), ("Beşli ve dörtlü", "Fifth and fourth")]),
    (("Tonal Merkez", "Tonal Centre"), [("Tonun 1., 3. ve 5. derecesi", "Degrees 1, 3 and 5"), ("Dizinin basamakları", "The steps of the scale"), ("Yeden ses ve oktav", "Leading tone and octave")]),
    (("Renkler", "Colours"), [("Altılılar ve ilk diziler", "Sixths and the first scales"), ("Armonik minör, iki yön", "Harmonic minor, both ways"), ("Yedililer", "Sevenths")]),
    (("Yürüyüşler ve Modlar", "Progressions and Modes"), [("Triton ve iki mod", "The tritone and two modes"), ("Değiştirilmiş dereceler", "Altered degrees"), ("Pes ve tiz", "Low and high")]),
    (("Karma Prova", "Mixed Rehearsal"), [("Karışık havuz", "The mixed pool"), ("Süreli", "Against the clock"), ("Karma işitme denemesi", "Mixed hearing trial")]),
]


def pair(p):
    return f"[[{p[0]}||{p[1]}]]"


def stair():
    out, n = [], 0
    for _, levels in PACKS:
        for level in levels:
            n += 1
            out.append(f'<button type="button" style="--i:{n}" aria-pressed="false" aria-label="[[Seviye||Level]] {n}: {pair(level)}"><span>{n}</span></button>')
    return "".join(out)


def packs():
    out, n = [], 0
    for title, levels in PACKS:
        items = "".join(f"<li>{pair(l)}</li>" for l in levels)
        out.append(f'<li><b>{pair(title)}</b><ol start="{n + 1}">{items}</ol></li>')
        n += len(levels)
    return "".join(out)


def arc(count=24):
    """choir_arc.dart'taki yerleşim: yarım daire, S A T B yan yana."""
    radii = [0.48, 0.74, 1.0]
    per = [round(count * r / sum(radii)) for r in radii]
    per[-1] = count - sum(per[:-1])
    edge, seats = 0.16, []
    for r, n in zip(radii, per):
        seats += [(math.pi - edge - i * (math.pi - 2 * edge) / (n - 1), r) for i in range(n)]
    seats.sort(key=lambda s: (-s[0], s[1]))
    groups = ""
    for g, part in enumerate("satb"):
        dots = "".join(
            f'<circle cx="{300 + 270 * r * math.cos(a):.1f}" cy="{300 - 270 * r * math.sin(a):.1f}" r="15"/>'
            for k, (a, r) in enumerate(seats) if k * 4 // count == g)
        groups += f'<g data-part="{part}">{dots}</g>'
    return f'<svg viewBox="0 0 600 330" aria-hidden="true">{groups}<rect x="272" y="296" width="56" height="16" rx="8"/></svg>'


KEYS = "".join(
    f'<button type="button"{" data-sharp" if i in (0, 1, 3, 4, 5) else ""}><span></span></button>' for i in range(8))
PLAY = "".join(f'<svg class="i-{n}" aria-hidden="true"><use href="#i-{n}"/></svg>' for n in ("sound", "next", "stop", "play"))


def render(src, lang, names):
    parts = {p.stem: p.read_text("utf-8") for p in (HERE / "parts").glob("*.html")}
    parts |= {"stair": stair(), "packs": packs(), "arc": arc(), "keys": KEYS, "playicons": PLAY, "v": version()}
    text = (HERE / src).read_text("utf-8")
    for _ in range(2):  # parçaların içinde de parça olabilir
        text = re.sub(r"\{\{(\w+)\}\}", lambda m: parts[m.group(1)], text)
    text = re.sub(r"\[\[(.*?)\|\|(.*?)\]\]", lambda m: m.group(1 if lang == "tr" else 2), text, flags=re.S)
    text = text.replace("%SELF%", names[0]).replace("%OTHER%", names[1])
    left = re.search(r"\[\[|\|\||\]\]|\{\{|\}\}", text)
    if left:
        raise SystemExit(f"{src} ({lang}): eşleşmeyen işaret: {text[left.start() - 40:left.start() + 40]!r}")
    return text


def version():
    h = hashlib.sha256()
    for f in ("style.css", "landing.css", "scenes.js", "site.js"):
        h.update((SITE / f).read_bytes())
    return h.hexdigest()[:8]


PAGES = [("home.html", "index.html", "en.html"), ("support.html", "destek.html", "support.html"), ("404.html", "404.html", None)]


def main():
    stale = []
    for src, tr, en in PAGES:
        for lang, name in (("tr", tr), ("en", en)):
            if not name:
                continue
            text = render(src, lang, (name, en if lang == "tr" else tr) if en else (name, name))
            target = SITE / name
            if "--check" in sys.argv:
                if not target.exists() or target.read_text("utf-8") != text:
                    stale.append(name)
            else:
                target.write_text(text, "utf-8")
    if stale:
        raise SystemExit("Güncel değil, tool/site/build.py çalıştırın: " + ", ".join(stale))


main()
