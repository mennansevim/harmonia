#!/usr/bin/env python3
"""Vocalart paket programı: tek veri kaynağı.

Bu betik programı (paket → seviye → adım → kontrol) tek tabloda tanımlar,
mekanik kontrolleri çalıştırır ve aynı veriden üç çıktı üretir:

  program.json                                   (ham veri)
  program-data.js                                (HTML ekranları için)
  ../../docs/product/PAKET_PROGRAMI_2026-12-03.md (okunacak belge)

Çalıştırma (repo kökünden):  python3 design-exports/paket-programi-2026-12-03/build_program.py
Geliştirici taslağıdır; eğitimci onayı yoktur.
"""

import json
import os
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))

# --- Görev türleri -----------------------------------------------------------
# today=True: bugün `PackageTaskKind` ile paket adımı olarak oynatılabilir.
KINDS = {
    "pitchPair": dict(label="Sesin yönü", skill="Yükseklik", today=True,
                      engine="PERC-01 iki ses karşılaştırma"),
    "contour": dict(label="Ezginin şekli", skill="Ezgi", today=True,
                    engine="Kontur sorusu"),
    "rhythm": dict(label="Ritim tekrarı", skill="Ritim", today=True,
                   engine="Ritim merdiveni / taslak desenler"),
    "interval": dict(label="Aralık", skill="Aralık", today=False,
                     engine="Aralık Eğitimi sorusu (quiz)"),
    "degree": dict(label="Nota derecesi", skill="Tonal", today=False,
                   engine="Nota Eğitimi, kadans + derece (tonalKey)"),
    "chord": dict(label="Akor", skill="Akor", today=False,
                  engine="Akor Tanıma sorusu (sentez)"),
    "scale": dict(label="Dizi", skill="Dizi", today=False,
                  engine="Dizi Tanıma sorusu"),
    "progression": dict(label="Yürüyüş", skill="Yürüyüş", today=False,
                        engine="Akor Yürüyüşleri sorusu"),
    "mdict": dict(label="Ezgi diktesi (pratik)", skill="Ezgi", today=False,
                  engine="Ezgi diktesi (3–7 nota, Do majör); duyduğun notaları klavyeden sıralama pratiği, kontrole girmez"),
    "rdict": dict(label="Ritim diktesi", skill="Ritim", today=False,
                  engine="Ritim diktesi (üç çizimden seç)"),
    "voices": dict(label="Kaç ses?", skill="Çok ses", today=False,
                   engine="Hazır 2/3/4 sesli piyano kayıtları"),
}

# Zorlaşan tek eksen. Her adım bunlardan yalnız birini değiştirir.
AXES = {
    "yeni-oge": "Yeni öğe",
    "yeni-gorev": "Yeni görev türü",
    "uzunluk": "Uzunluk",
    "incelik": "İncelik (daha yakın sesler)",
    "yon": "Yön",
    "bolge": "Bölge (pes/tiz)",
    "rehber": "Görsel yardım kalkar",
    "dinleme": "Dinleme hakkı azalır",
    "sure": "Süre sınırı",
    "karma": "Karma havuz",
    "figur": "Yeni ritim figürü",
}

INTERVAL_NAMES = {"M2": "büyük 2'li", "m2": "küçük 2'li", "M3": "büyük 3'lü",
                  "m3": "küçük 3'lü", "P5": "tam 5'li", "P4": "tam 4'lü",
                  "P8": "oktav", "M6": "büyük 6'lı", "m6": "küçük 6'lı",
                  "m7": "küçük 7'li", "M7": "büyük 7'li", "A4": "triton"}
# Derece dili: motor tonu her soruda değiştirir (quiz.dart `_questionKey`),
# bu yüzden "Do" değil "1. derece". Sol majörde 1-3-5 = Sol-Si-Re.
DEGREE_NAMES = {0: "1", 2: "2", 4: "3", 5: "4", 7: "5", 9: "6", 11: "7",
                10: "♭7", 6: "♯4", 3: "♭3", 8: "♭6", 1: "♭2"}


def step(sid, kind, title, axis, content, new=(), note=None, mic=False,
         blocked=None, optional=False):
    return dict(id=sid, kind=kind, title=title, axis=axis, content=content,
                new=list(new), note=note, mic=mic, blocked=blocked,
                optional=optional)


def check(cid, title, parts):
    """parts: [(step_id_used_as_content, review_step_id)]"""
    return dict(id=cid, title=title, parts=[dict(of=a, review=b) for a, b in parts])


# --- Program -------------------------------------------------------------------
# P1 kodda var; id'ler ve içerik birebir korunur (kullanıcı defteri bu id'lerde).
P1 = dict(
    id="music-intro", n=1, title="Müziğe Başlangıç", existing=True,
    start="Müziğe başla",
    tier="Ücretsiz", weeks="1",
    promise="İki sesin yönünü ve düzenli vuruşu duyar, kısa bir motifin şeklini söylersin.",
    levels=[
        dict(id="music-intro.l1", n=1, title="Yön ve vuruş",
             goal="İki sesin yönünü ve temel vuruşu kısa örnekte duymak.",
             steps=[
                 step("music-intro.l1.s1", "pitchPair", "İki sesin yönünü bul", "yeni-gorev",
                      dict(exercise="draft-perc-highlow-200", cents=200)),
                 step("music-intro.l1.s2", "pitchPair", "Daha yakın iki ses", "incelik",
                      dict(exercise="draft-perc-highlow-100", cents=100)),
                 step("music-intro.l1.s3", "rhythm", "Vuruşu duy ve dokun", "yeni-gorev",
                      dict(exercise="draft-rhythm-quarters", beats=4)),
                 step("music-intro.l1.s4", "rhythm", "Vuruşu sürdür", "figur",
                      dict(exercise="draft-rhythm-eighths", beats=5)),
                 step("music-intro.l1.s5", "rhythm", "Altı vuruşluk ritim", "uzunluk",
                      dict(exercise="ladder-rhythm-6", beats=6)),
             ],
             check=check("music-intro.l1.check", "Seviye 1 kontrolü",
                         [("music-intro.l1.s2", "music-intro.l1.s2"),
                          ("music-intro.l1.s4", "music-intro.l1.s4")])),
        dict(id="music-intro.l2", n=2, title="Kısa motifler",
             goal="Yön ve vuruşu kısa bir motifte birlikte kullanmak.",
             steps=[
                 step("music-intro.l2.s1", "contour", "Üç notalık ezgi", "yeni-gorev",
                      dict(exercise="draft-contour-3", notes=3)),
                 step("music-intro.l2.s2", "rhythm", "Yedi vuruşluk ritim", "uzunluk",
                      dict(exercise="ladder-rhythm-7", beats=7)),
                 step("music-intro.l2.s3", "contour", "Dört notalık ezgi", "uzunluk",
                      dict(exercise="draft-contour-4", notes=4)),
                 step("music-intro.l2.s4", "rhythm", "Sekiz vuruşluk ritim", "uzunluk",
                      dict(exercise="ladder-rhythm-8", beats=8)),
                 step("music-intro.l2.s5", "rhythm", "Dokuz vuruşluk ritim", "uzunluk",
                      dict(exercise="ladder-rhythm-9", beats=9)),
             ],
             check=check("music-intro.l2.check", "Seviye 2 kontrolü",
                         [("music-intro.l2.s3", "music-intro.l2.s3"),
                          ("music-intro.l2.s4", "music-intro.l2.s4")])),
    ],
)


def iv(pool, new, direction="up", register="orta"):
    return dict(pool=pool, direction=direction, register=register), new


def lvl(pid, n, title, goal, steps, chk_title, parts):
    lid = f"{pid}.l{n}"
    return dict(id=lid, n=n, title=title, goal=goal, steps=steps,
                check=check(f"{lid}.check", chk_title, parts))


IV6 = ["M2", "m2", "M3", "m3", "P5", "P4"]
IV7 = IV6 + ["P8"]
IV9 = IV7 + ["M6", "m6"]
IV11 = IV9 + ["m7", "M7"]
IV12 = IV11 + ["A4"]


def ivstep(sid, title, axis, pool, new=(), direction="up", register="orta", note=None):
    return step(sid, "interval", title, axis,
                dict(pool=pool, direction=direction, register=register),
                new=new, note=note)


P2id = "steps-leaps"
P2 = dict(
    id=P2id, n=2, title="Adımlar ve Atlamalar", tier="Ücretsiz (öneri)", weeks="1–2",
    start="Tam ses ve yarım sese başla",
    promise="Tam ses ile yarım sesi, üçlüleri, dörtlü ve beşliyi ayırır; üç-dört notalık ezgiyi yazarsın.",
    levels=[
        lvl(P2id, 1, "Tam ses, yarım ses", "En küçük iki adımı ve çok yakın iki sesi ayırmak.", [
            step(f"{P2id}.l1.s1", "pitchPair", "Isınma: inceldi mi, kalınlaştı mı?", "incelik",
                 dict(exercise="draft-perc-highlow-50", cents=50), optional=True,
                 note="İsteğe bağlı ısınma; seviyeyi geçmek için gerekmez."),
            ivstep(f"{P2id}.l1.s2", "Yeni: tam ses ve yarım ses", "yeni-gorev",
                   ["M2", "m2"], new=["M2", "m2"],
                   note="Önce aynı başlangıç notasından iki örnek: Do–Re♭ ve Do–Re. "
                        "Sonra başlangıç notası değişir. Sabit başlangıç notası modu "
                        "kodda doğrulanmadı (yeni geliştirme olabilir)."),
            step(f"{P2id}.l1.s3", "rhythm", "On vuruşluk ritim", "uzunluk",
                 dict(exercise="ladder-rhythm-10", beats=10),
                 note="Merdivende noktalı yardımın son basamağı."),
            step(f"{P2id}.l1.s4", "mdict", "İlk dikte: üç nota", "yeni-gorev",
                 dict(length=3)),
        ], "Seviye 1 kontrolü", [(f"{P2id}.l1.s2", f"{P2id}.l1.s2"),
                                  (f"{P2id}.l1.s3", f"{P2id}.l1.s3")]),
        lvl(P2id, 2, "Üçlüler", "Majör ve minör renginin çekirdeğini, iki üçlüyü tanımak.", [
            ivstep(f"{P2id}.l2.s1", "Yeni: büyük ve küçük 3'lü", "yeni-oge",
                   ["M2", "m2", "M3", "m3"], new=["M3", "m3"]),
            step(f"{P2id}.l2.s2", "rhythm", "Vuruş arasına düşen giriş", "figur",
                 dict(exercise="draft-rhythm-syncopation", beats=4)),
            step(f"{P2id}.l2.s3", "rdict", "Ritim diktesi: üç çizimden seç", "yeni-gorev",
                 dict(level=1)),
            step(f"{P2id}.l2.s4", "rhythm", "On bir vuruş, noktasız", "rehber",
                 dict(exercise="ladder-rhythm-11", beats=11),
                 note="Merdivende 11 vuruşta nokta kalkar ve vuruş 1 artar: iki eksen. "
                      "Bu yüzden ayrı adım ve kontrolde yok. Öneri: 10 vuruşun noktasız "
                      "varyantı (yeni geliştirme)."),
        ], "Seviye 2 kontrolü", [(f"{P2id}.l2.s1", f"{P2id}.l2.s1"),
                                  (f"{P2id}.l2.s2", f"{P2id}.l2.s2")]),
        lvl(P2id, 3, "Beşli ve dörtlü", "Ezgilerin en sık sıçramalarını tanımak ve dört notayı yazmak.", [
            ivstep(f"{P2id}.l3.s1", "Yeni: tam 5'li", "yeni-oge",
                   ["M2", "m2", "M3", "m3", "P5"], new=["P5"]),
            ivstep(f"{P2id}.l3.s2", "Yeni: tam 4'lü", "yeni-oge", IV6, new=["P4"]),
            step(f"{P2id}.l3.s3", "mdict", "Dikte: dört nota", "uzunluk", dict(length=4)),
            step(f"{P2id}.l3.s4", "rhythm", "On iki vuruşluk ritim", "uzunluk",
                 dict(exercise="ladder-rhythm-12", beats=12)),
        ], "Seviye 3 kontrolü", [(f"{P2id}.l3.s2", f"{P2id}.l3.s2"),
                                  (f"{P2id}.l3.s4", f"{P2id}.l3.s4")]),
    ],
)

P3id = "tonal-centre"
P3 = dict(
    id=P3id, n=3, title="Tonal Merkez", tier="Premium (öneri)", weeks="2",
    promise="Kadanstan sonra tonun merkezini ve yedi derecesini bulur; aralıkları inerken de tanır, majör/minör akoru ayırırsın.",
    levels=[
        lvl(P3id, 1, "1., 3. ve 5. derece", "Tonal merkezi duyup üçlünün seslerini derece olarak bulmak.", [
            step(f"{P3id}.l1.s1", "degree", "Tonun 1., 3. ve 5. derecesi", "yeni-gorev",
                 dict(pool=[0, 4, 7], cadence=True), new=[0, 4, 7],
                 note="Ton her soruda değişir: Sol majörde 1-3-5 = Sol–Si–Re. "
                      "Uygulamadaki cevap etiketlerinin derece mi solfej mi "
                      "gösterileceği ayrı karar."),
            ivstep(f"{P3id}.l1.s2", "Altı aralık, bu kez inerek", "yon", IV6, direction="down"),
            step(f"{P3id}.l1.s3", "mdict", "Dikte: beş nota", "uzunluk", dict(length=5)),
            step(f"{P3id}.l1.s4", "rhythm", "On üç vuruşluk ritim", "uzunluk",
                 dict(exercise="ladder-rhythm-13", beats=13)),
        ], "Seviye 1 kontrolü", [(f"{P3id}.l1.s1", f"{P3id}.l1.s1"),
                                  (f"{P3id}.l1.s2", f"{P3id}.l1.s2")]),
        lvl(P3id, 2, "Dizinin basamakları", "Majör dizinin altı basamağını ve oktavı tanımak.", [
            step(f"{P3id}.l2.s1", "degree", "Yeni dereceler: 2., 4. ve 6.", "yeni-oge",
                 dict(pool=[0, 4, 7, 2, 5, 9], cadence=True), new=[2, 5, 9]),
            ivstep(f"{P3id}.l2.s2", "Yeni: oktav", "yeni-oge", IV7, new=["P8"]),
            step(f"{P3id}.l2.s3", "rdict", "Ritim diktesi: daha yoğun", "uzunluk", dict(level=2)),
            step(f"{P3id}.l2.s4", "rhythm", "On dört vuruşluk ritim", "uzunluk",
                 dict(exercise="ladder-rhythm-14", beats=14)),
        ], "Seviye 2 kontrolü", [(f"{P3id}.l2.s1", f"{P3id}.l2.s1"),
                                  (f"{P3id}.l2.s4", f"{P3id}.l2.s4")]),
        lvl(P3id, 3, "Yeden ses ve ilk akorlar", "Dizinin yedi derecesini tamamlamak, majörü minörden ayırmak.", [
            step(f"{P3id}.l3.s1", "degree", "Yeden ses: 7. derece", "yeni-oge",
                 dict(pool=[0, 4, 7, 2, 5, 9, 11], cadence=True), new=[11]),
            step(f"{P3id}.l3.s2", "chord", "Akor: majör mü minör mü?", "yeni-gorev",
                 dict(pool=["maj", "min"]), new=["maj", "min"]),
            ivstep(f"{P3id}.l3.s3", "Yedi aralık, yön karışık", "yon", IV7, direction="mixed",
                   note="Kodda `mixed` her soruda rastgele yukarı/aşağı demek; armonik değil."),
            step(f"{P3id}.l3.s4", "mdict", "Dikte: altı nota", "uzunluk", dict(length=6)),
        ], "Seviye 3 kontrolü", [(f"{P3id}.l3.s1", f"{P3id}.l3.s1"),
                                  (f"{P3id}.l3.s2", f"{P3id}.l3.s2")]),
    ],
)

P4id = "colours"
P4 = dict(
    id=P4id, n=4, title="Renkler", tier="Premium (öneri)", weeks="2",
    promise="Altılı ve yedili aralıkları, yedili akorları ve ilk dizileri tanırsın; ritim merdivenini bitirirsin.",
    levels=[
        lvl(P4id, 1, "Altılılar ve diziler", "Geniş aralıkları ve majör/minör diziyi duymak.", [
            ivstep(f"{P4id}.l1.s1", "Yeni: büyük ve küçük 6'lı", "yeni-oge", IV9, new=["M6", "m6"]),
            step(f"{P4id}.l1.s2", "scale", "Dizi: majör mü doğal minör mü?", "yeni-gorev",
                 dict(pool=["major", "natural_minor"]), new=["major", "natural_minor"]),
            step(f"{P4id}.l1.s3", "chord", "Yeni akor: dominant 7'li", "yeni-oge",
                 dict(pool=["maj", "min", "dom7"]), new=["dom7"],
                 note="Önce aynı kökte: Do majör (Do–Mi–Sol) ↔ Do7 (+Si♭). Farkı "
                      "duyduktan sonra minör seçeneklere döner. Aynı kökte "
                      "karşılaştırma yeni geliştirme."),
            step(f"{P4id}.l1.s4", "rhythm", "On beş vuruşluk ritim", "uzunluk",
                 dict(exercise="ladder-rhythm-15", beats=15)),
        ], "Seviye 1 kontrolü", [(f"{P4id}.l1.s1", f"{P4id}.l1.s1"),
                                  (f"{P4id}.l1.s2", f"{P4id}.l1.s2")]),
        lvl(P4id, 2, "Gerilim", "Simetrik akorları ve armonik minörün rengini tanımak.", [
            step(f"{P4id}.l2.s1", "chord", "Yeni akorlar: eksik ve artık", "yeni-oge",
                 dict(pool=["maj", "min", "dom7", "dim", "aug"]), new=["dim", "aug"],
                 note="Önce aynı kökte: Do majör ↔ Do artık (Sol → Sol♯), Do minör ↔ "
                      "Do eksik (Sol → Sol♭); sonra önceki akorlar geri gelir."),
            step(f"{P4id}.l2.s2", "scale", "Yeni dizi: armonik minör", "yeni-oge",
                 dict(pool=["major", "natural_minor", "harmonic_minor"]), new=["harmonic_minor"]),
            ivstep(f"{P4id}.l2.s3", "Dokuz aralık, pes ve tiz bölgede", "bolge", IV9,
                   register="pes+tiz"),
            step(f"{P4id}.l2.s4", "rdict", "Ritim diktesi: senkoplu", "figur", dict(level=3)),
        ], "Seviye 2 kontrolü", [(f"{P4id}.l2.s1", f"{P4id}.l2.s1"),
                                  (f"{P4id}.l2.s2", f"{P4id}.l2.s2")]),
        lvl(P4id, 3, "Yedililer", "Yedili aralık ve akorları, pentatonik dizileri tanımak.", [
            ivstep(f"{P4id}.l3.s1", "Yeni: küçük ve büyük 7'li", "yeni-oge", IV11, new=["m7", "M7"]),
            step(f"{P4id}.l3.s2", "chord", "Yeni akorlar: minör 7 ve majör 7", "yeni-oge",
                 dict(pool=["maj", "min", "dom7", "dim", "aug", "min7", "maj7"]),
                 new=["min7", "maj7"],
                 note="Önce aynı kökte: Do maj7 ↔ Do7 (yalnız Si ↔ Si♭), Do min7 ↔ "
                      "Do7 (Mi ↔ Mi♭); sonra önceki akorlar seçeneklere döner."),
            step(f"{P4id}.l3.s3", "scale", "Yeni diziler: iki pentatonik", "yeni-oge",
                 dict(pool=["major", "natural_minor", "harmonic_minor",
                            "pentatonic_major", "pentatonic_minor"]),
                 new=["pentatonic_major", "pentatonic_minor"]),
            step(f"{P4id}.l3.s4", "rhythm", "On altı vuruş: merdivenin sonu", "uzunluk",
                 dict(exercise="ladder-rhythm-16", beats=16)),
        ], "Seviye 3 kontrolü", [(f"{P4id}.l3.s1", f"{P4id}.l3.s1"),
                                  (f"{P4id}.l3.s4", f"{P4id}.l3.s4")]),
    ],
)

P5id = "progressions-modes"
P5 = dict(
    id=P5id, n=5, title="Yürüyüşler ve Modlar", tier="Premium (öneri)", weeks="2–3",
    promise="Pop ve klasik akor yürüyüşlerini, modları ve değiştirilmiş dereceleri tanırsın; ritmi tek dinlemede yakalarsın.",
    levels=[
        lvl(P5id, 1, "Kadans", "İki temel yürüyüşü ayırmak; aralıkları tamamlamak.", [
            step(f"{P5id}.l1.s1", "progression", "Yürüyüş: I-IV-V-I ve I-V-vi-IV", "yeni-gorev",
                 dict(pool=["I-IV-V-I", "I-V-vi-IV"]), new=["I-IV-V-I", "I-V-vi-IV"]),
            ivstep(f"{P5id}.l1.s2", "Yeni: triton, 12 aralık tamam", "yeni-oge", IV12, new=["A4"]),
            step(f"{P5id}.l1.s3", "scale", "Yeni modlar: Dor ve Miksolidya", "yeni-oge",
                 dict(pool=["major", "natural_minor", "harmonic_minor", "pentatonic_major",
                            "pentatonic_minor", "dorian", "mixolydian"]),
                 new=["dorian", "mixolydian"]),
            step(f"{P5id}.l1.s4", "mdict", "Dikte: yedi nota", "uzunluk", dict(length=7),
                 note="Dikte merdiveninin son basamağı."),
        ], "Seviye 1 kontrolü", [(f"{P5id}.l1.s1", f"{P5id}.l1.s1"),
                                  (f"{P5id}.l1.s2", f"{P5id}.l1.s2")]),
        lvl(P5id, 2, "Pop yürüyüşleri", "Dört yürüyüşü, değiştirilmiş sesleri ve iki modu daha tanımak.", [
            step(f"{P5id}.l2.s1", "progression", "Yeni: I-vi-IV-V ve I-iii-IV-V", "yeni-oge",
                 dict(pool=["I-IV-V-I", "I-V-vi-IV", "I-vi-IV-V", "I-iii-IV-V"]),
                 new=["I-vi-IV-V", "I-iii-IV-V"]),
            step(f"{P5id}.l2.s2", "degree", "Değiştirilmiş dereceler: ♭7, ♯4, ♭3", "yeni-oge",
                 dict(pool=[0, 4, 7, 2, 5, 9, 11, 10, 6, 3], cadence=True), new=[10, 6, 3]),
            step(f"{P5id}.l2.s3", "scale", "Yeni modlar: Lidya ve Frig", "yeni-oge",
                 dict(pool=["major", "natural_minor", "harmonic_minor", "pentatonic_major",
                            "pentatonic_minor", "dorian", "mixolydian", "lydian", "phrygian"]),
                 new=["lydian", "phrygian"]),
            step(f"{P5id}.l2.s4", "rhythm", "Usta: on vuruş, tek dinleme", "dinleme",
                 dict(exercise="ladder-rhythm-master-10", beats=10, listens=1)),
        ], "Seviye 2 kontrolü", [(f"{P5id}.l2.s1", f"{P5id}.l2.s1"),
                                  (f"{P5id}.l2.s4", f"{P5id}.l2.s4")]),
        lvl(P5id, 3, "Minör renk", "İki minör yürüyüşü karşılaştırmak; önceki dereceleri ve dizileri yeni bölgelerde yeniden duymak.", [
            step(f"{P5id}.l3.s1", "progression", "Yeni: vi-IV-I-V ve i-VI-III-VII", "yeni-oge",
                 dict(pool=["I-IV-V-I", "I-V-vi-IV", "I-vi-IV-V", "I-iii-IV-V",
                            "vi-IV-I-V", "i-VI-III-VII"]),
                 new=["vi-IV-I-V", "i-VI-III-VII"],
                 note="Seviyenin merkezi: aynı akorlarla minörden başlayan iki yürüyüşü karşılaştır."),
            step(f"{P5id}.l3.s2", "chord", "Minör renk akorları: yarım eksik ve eksik 7'li", "yeni-oge",
                 dict(pool=["maj", "min", "dom7", "dim", "aug", "min7", "maj7", "hdim7", "dim7"]),
                 new=["hdim7", "dim7"],
                 note="Önce aynı kökte: Do min7 ↔ Do ø7 (Sol → Sol♭) ↔ Do °7."),
            step(f"{P5id}.l3.s3", "degree", "On derece, pes ve tiz bölgede", "bolge",
                 dict(pool=[0, 4, 7, 2, 5, 9, 11, 10, 6, 3], cadence=True, register="pes+tiz")),
            step(f"{P5id}.l3.s4", "scale", "Dokuz dizi, pes ve tiz bölgede", "bolge",
                 dict(pool=["major", "natural_minor", "harmonic_minor", "pentatonic_major",
                            "pentatonic_minor", "dorian", "mixolydian", "lydian", "phrygian"],
                      register="pes+tiz")),
        ], "Seviye 3 kontrolü", [(f"{P5id}.l3.s1", f"{P5id}.l3.s1"),
                                  (f"{P5id}.l3.s2", f"{P5id}.l3.s2")]),
    ],
)

P6id = "mixed-rehearsal"
TIMER_NOTE = ("Sayaç ses bittikten sonra başlar. Bugün sesle birlikte başlıyor "
              "(quiz_view.dart `_startTimer`); yeni geliştirme.")
P6 = dict(
    id=P6id, n=6, title="Karma Prova", tier="Premium (öneri)", weeks="2–3",
    start="Karma provaya başla",
    promise="Yeni öğe yok: öğrendiklerini önce süresiz, sonra süreli ve tek dinlemeyle karışık kullanırsın.",
    levels=[
        lvl(P6id, 1, "Karışık havuz", "Tüm aralık ve akorları her bölgede, karışık yönde, süresiz ayırmak.", [
            ivstep(f"{P6id}.l1.s1", "12 aralık, her bölgede", "bolge", IV12,
                   direction="mixed", register="tüm"),
            step(f"{P6id}.l1.s2", "chord", "9 akor, her bölgede", "bolge",
                 dict(pool=["maj", "min", "dom7", "dim", "aug", "min7", "maj7", "hdim7", "dim7"],
                      register="tüm")),
            step(f"{P6id}.l1.s3", "rhythm", "Usta: on bir vuruş", "uzunluk",
                 dict(exercise="ladder-rhythm-master-11", beats=11, listens=1)),
            step(f"{P6id}.l1.s4", "mdict", "Dikte: yedi nota, iki dinleme", "dinleme",
                 dict(length=7, listens=2),
                 note="Diktede dinleme sınırı kodda yok (yeni geliştirme)."),
        ], "Seviye 1 kontrolü", [(f"{P6id}.l1.s1", f"{P6id}.l1.s1"),
                                  (f"{P6id}.l1.s2", f"{P6id}.l1.s2")]),
        lvl(P6id, 2, "Süreli", "Aynı havuzları her soru için 15 saniyede cevaplamak.", [
            step(f"{P6id}.l2.s1", "degree", "On derece, soru başı 15 sn", "sure",
                 dict(pool=[0, 4, 7, 2, 5, 9, 11, 10, 6, 3], cadence=True, seconds=15),
                 note=TIMER_NOTE),
            step(f"{P6id}.l2.s2", "scale", "Dokuz dizi, soru başı 15 sn", "sure",
                 dict(pool=["all-9"], seconds=15), note=TIMER_NOTE),
            step(f"{P6id}.l2.s3", "progression", "Altı yürüyüş, soru başı 15 sn", "sure",
                 dict(pool=["all-6"], seconds=15), note=TIMER_NOTE),
            step(f"{P6id}.l2.s4", "rhythm", "Usta: on üç vuruş", "uzunluk",
                 dict(exercise="ladder-rhythm-master-13", beats=13, listens=1)),
        ], "Seviye 2 kontrolü", [(f"{P6id}.l2.s1", f"{P6id}.l2.s1"),
                                  (f"{P6id}.l2.s3", f"{P6id}.l2.s3")]),
        lvl(P6id, 3, "Karma işitme denemesi", "Farklı becerileri tek turda, önce süresiz sonra süreli kullanmak.", [
            step(f"{P6id}.l3.s1", "interval", "Karma tur: aralık + akor + dizi, süresiz", "karma",
                 dict(pool=["IV12", "CH9", "SC9"]),
                 note="Tek turda farklı beceri karışımı kodda yok (yeni geliştirme)."),
            step(f"{P6id}.l3.s2", "interval", "Karma tur, soru başı 15 sn", "sure",
                 dict(pool=["IV12", "CH9", "SC9"], seconds=15), note=TIMER_NOTE),
            step(f"{P6id}.l3.s3", "rhythm", "Usta: on altı vuruş", "uzunluk",
                 dict(exercise="ladder-rhythm-master-16", beats=16, listens=1)),
            step(f"{P6id}.l3.s4", "rdict", "Ritim diktesi: en üst basamak", "uzunluk",
                 dict(level="son")),
        ], "Karma işitme denemesi", [(f"{P6id}.l3.s2", f"{P6id}.l3.s2"),
                                     (f"{P6id}.l3.s3", f"{P6id}.l3.s3")]),
    ],
)

PACKAGES = [P1, P2, P3, P4, P5, P6]

# İsteğe bağlı söyleme şeridi: kontrollere girmez, mikrofon, cihazda doğrulanmadı.
SING_STRAND = [
    dict(after=2, title="Tek notayı söyle", engine="Tek ses istasyonu", mic=True),
    dict(after=2, title="Ezgi tekrarı 1–4 (3–4 nota)", engine="Ezgi tekrarı merdiveni", mic=True),
    dict(after=3, title="Ezgi tekrarı 5–9 (5–6 nota)", engine="Ezgi tekrarı merdiveni", mic=True),
    dict(after=4, title="Alkışla ritim (aksak dahil)", engine="Alkış ritmi", mic=True),
    dict(after=5, title="Ezgi tekrarı 10–14 (7–8 nota)", engine="Ezgi tekrarı merdiveni", mic=True),
    dict(after=6, title="Kaç ses? Hazır 2/3/4 sesli piyano kaydını dinle, sesleri alttan üste tek tek söyle",
         engine="Hazır piyano kayıtları", mic=True,
         blocked="Kayıtlar bekleniyor; kapalı (AGENTS.md). Zorunlu sırada değil."),
]

# Zorunlu yolun dışındaki ek pratik: P5'in son seviyesini hafifletmek için
# buraya taşındı. Paket ilerlemesini etkilemez, kontrollere ve P6 havuzlarına girmez.
EXTRA_STRAND = [
    dict(after=5, kind="scale", title="Ek diziler: melodik minör ve blues",
         content="11 dizi (9 + melodic_minor, blues)"),
    dict(after=5, kind="degree", title="Son iki kromatik derece: ♭6 ve ♭2",
         content="Kadans + 12 derece"),
]


# --- Mekanik kontroller -----------------------------------------------------
def signature(s):
    c = dict(s["content"])
    return (s["kind"], json.dumps(c, sort_keys=True, ensure_ascii=False))


def run_checks():
    problems, notes = [], []
    seen = {}
    pools = defaultdict(list)  # kind -> [(step id, pool set)]
    ids = set()
    for p in PACKAGES:
        for l in p["levels"]:
            level_ids = {s["id"] for s in l["steps"]}
            for s in l["steps"]:
                if s["id"] in ids:
                    problems.append(f"Tekrarlanan id: {s['id']}")
                ids.add(s["id"])
                if s["axis"] not in AXES:
                    problems.append(f"{s['id']}: bilinmeyen eksen {s['axis']}")
                sig = signature(s)
                if sig in seen:
                    problems.append(f"Aynı içerik iki kez: {s['id']} = {seen[sig]}")
                seen[sig] = s["id"]
                pool = s["content"].get("pool")
                if pool and s["kind"] in ("interval", "degree", "chord", "scale", "progression") \
                        and all(not str(x).startswith(("all-", "IV", "CH", "SC")) for x in pool):
                    pools[s["kind"]].append((s["id"], set(map(str, pool))))
                for x in s["new"]:
                    if pool is not None and x not in pool:
                        problems.append(f"{s['id']}: yeni öğe {x} havuzda yok")
            for part in l["check"]["parts"]:
                if part["of"] not in level_ids or part["review"] not in level_ids:
                    problems.append(f"{l['check']['id']}: başka seviyeden adım")
            if len(l["check"]["parts"]) != 2:
                problems.append(f"{l['check']['id']}: kontrol iki bölüm değil")
            for part in l["check"]["parts"]:
                s = next(x for x in l["steps"] if x["id"] == part["of"])
                if s.get("blocked"):
                    problems.append(f"{l['check']['id']}: kapalı adım kontrolde")
                if s["axis"] == "rehber":
                    problems.append(f"{l['check']['id']}: iki eksenli ritim adımı kontrolde")
                if s.get("optional"):
                    problems.append(f"{l['check']['id']}: isteğe bağlı adım kontrolde")
                if s["kind"] == "mdict":
                    problems.append(f"{l['check']['id']}: dikte (pratik) kontrolde")
            # Seviye yeni öğe tanıtıyorsa kontrol en az bir yeni öğe adımını içerir.
            new_steps = {x["id"] for x in l["steps"] if x["new"]}
            if new_steps and not new_steps & {pt["of"] for pt in l["check"]["parts"]}:
                problems.append(f"{l['check']['id']}: seviyenin yeni öğesi kontrolde yok")
            for s in l["steps"]:
                ex = s["content"].get("exercise", "")
                if "/" in ex:
                    problems.append(f"{s['id']}: birden çok desen tek adımda ({ex})")
            if sum(1 for x in l["steps"] if x["new"]) > 3:
                problems.append(f"{l['id']}: dört havuz birden büyüyor")
    for kind, rows in pools.items():
        for (a, pa), (b, pb) in zip(rows, rows[1:]):
            if not pa <= pb:
                problems.append(f"{kind}: havuz küçüldü {a} → {b}")
    # Yeni öğe yalnız bir kez tanıtılır.
    introduced = {}
    for p in PACKAGES:
        for l in p["levels"]:
            for s in l["steps"]:
                for x in s["new"]:
                    key = (s["kind"], str(x))
                    if key in introduced:
                        problems.append(f"{x} iki kez tanıtıldı: {introduced[key]}, {s['id']}")
                    introduced[key] = s["id"]
    total = sum(len(l["steps"]) for p in PACKAGES for l in p["levels"])
    today = sum(1 for p in PACKAGES for l in p["levels"] for s in l["steps"]
                if KINDS[s["kind"]]["today"] and not s.get("blocked"))
    notes.append(f"{len(PACKAGES)} paket, {sum(len(p['levels']) for p in PACKAGES)} seviye, "
                 f"{total} çalışma adımı; {len(seen)} farklı içerik imzası.")
    notes.append(f"Bugün paket adımı olarak oynatılabilen: {today}/{total}.")
    return problems, notes


# --- Çıktılar -----------------------------------------------------------------
def content_text(s):
    c = s["content"]
    k = s["kind"]
    if k == "pitchPair":
        return f"`{c['exercise']}` · {c['cents']} cent"
    if k == "contour":
        return f"`{c['exercise']}` · {c['notes']} nota"
    if k == "rhythm":
        extra = " · tek dinleme" if c.get("listens") == 1 else ""
        return f"`{c['exercise']}` · {c['beats']} vuruş{extra}"
    if k == "interval":
        pool = c["pool"]
        if pool and pool[0] in ("IV12",):
            t = f" · {c['seconds']} sn" if c.get("seconds") else " · süresiz"
            return f"12 aralık + 9 akor + 9 dizi karışık{t}"
        d = {"up": "çıkan", "down": "inen", "mixed": "yön karışık"}[c.get("direction", "up")]
        return f"{len(pool)} aralık ({', '.join(pool)}) · {d} · {c.get('register', 'orta')} bölge"
    if k == "degree":
        pool = c["pool"]
        names = ", ".join(DEGREE_NAMES[x] for x in pool)
        t = f" · {c['seconds']} sn" if c.get("seconds") else ""
        r = f" · {c['register']} bölge" if c.get("register") else ""
        return f"Kadans + {len(pool)} derece ({names}) · ton her soruda değişir{r}{t}"
    if k in ("chord", "scale", "progression"):
        pool = c["pool"]
        t = f" · {c['seconds']} sn" if c.get("seconds") else ""
        r = f" · {c['register']} bölge" if c.get("register") else ""
        if pool and str(pool[0]).startswith("all-"):
            return f"Tüm havuz ({pool[0][4:]}){t}"
        return f"{len(pool)} öğe ({', '.join(pool)}){r}{t}"
    if k == "mdict":
        l = f" · {c['listens']} dinleme" if c.get("listens") else ""
        return f"{c['length']} nota, Do majör, Do'dan başlar{l}"
    if k == "rdict":
        return f"Basamak {c['level']}"
    if k == "voices":
        return "2 / 3 / 4 ses"
    return json.dumps(c, ensure_ascii=False)


def status_text(s):
    if s.get("blocked"):
        return "⛔ Kayıt bekliyor"
    opt = " · isteğe bağlı" if s.get("optional") else ""
    if KINDS[s["kind"]]["today"]:
        return "✅ Bugün" + opt
    return "🔧 Yeni görev türü" + opt


def write_md(problems, notes):
    L = []
    w = L.append
    w("# Vocalart paket programı — 6 paket, 17 seviye (taslak)")
    w("")
    w("**Tarih:** 2026-12-03 · **Durum:** geliştirici taslağı, eğitimci onayı yok · "
      "**Kaynak veri:** `design-exports/paket-programi-2026-12-03/build_program.py` "
      "(belge, `program.json` ve ekran tasarımı aynı tablodan üretilir).")
    w("")
    w("Görsel karşılığı: `design-exports/paket-programi-2026-12-03/index.html` "
      "(program haritası, paket detayı, paket bitti → sıradaki açıldı).")
    w("")
    w("**Revizyon (aynı gün):** PKG-02 ürün incelemesinin önerileri işlendi: P2 ilk dersi "
      "aynı notadan iki örnekle açılır ve 50 cent isteğe bağlı ısınmadır; dikte pratiktir; "
      "P3 derece dilini kullanır; P4 yeni akorları önce aynı kökte karşılaştırır; P5'in son "
      "seviyesi hafifledi (melodik minör, blues, ♭6/♭2 ek pratiğe taşındı); P6 \"Karma Prova\" "
      "oldu, ilk karma tur süresiz, birleşik ritim satırları tek desene indi, \"Kaç ses?\" "
      "zorunlu sıradan çıktı.")
    w("")
    w("## 1. Neden")
    w("")
    w("Bugün kodda tek paket var: **Müziğe Başlangıç** (2 seviye). İkisini geçen "
      "öğrenci \"Paket tamamlandı\" kartında kalıyor; sıradaki paket tanımlı olmadığı "
      "için açılacak bir şey yok. Bu belge, uygulamada zaten çalışan içerikten "
      "(aralık/derece/akor/dizi/yürüyüş merdivenleri, ritim merdiveni, dikteler) "
      "ses kaydı gerektirmeden kurulabilen, birbirini tekrar etmeyen ve kademeli "
      "zorlaşan bir program önerir.")
    w("")
    w("## 2. Tasarım kuralları")
    w("")
    w("1. **Bir adım, bir eksen.** Her adım tam olarak bir şeyi zorlaştırır: "
      + ", ".join(f"*{v}*" for v in AXES.values()) + ".")
    w("2. **Yeni öğe bir kez tanıtılır**; sonra yalnız başka bir eksende (yön, bölge, süre, "
      "dinleme hakkı) geri gelir. Aynı (tür, içerik) çifti programda iki kez yok.")
    w("3. **Havuz yalnız büyür.** Her becerinin cevap havuzu paketten pakete genişler, hiç daralmaz.")
    w("4. **Seviye biçimi:** P1'de 5 alıştırma + 1 kontrol. P2–P6'da **4 alıştırma + 1 kontrol**: "
      "yeni görev türleri (aralık, akor, dikte) tek tek daha uzun sürüyor; bir seviye ~20 dakikada kalsın diye.")
    w("5. **Kontrol iki bölüm**, ikisi de o seviyenin kendi adımlarından; başarısız bölüm ilgili "
      "adımı tekrar önerir (P1 kuralı). İki eksenli ritim adımı (11 vuruş, noktasız) ve kayıt "
      "bekleyen adımlar kontrole girmez.")
    w("6. **Geçme ölçütü yeni uydurulmaz.** Dinleme bölümleri: kullanıcı kararı **4'te 3**. Ritim: "
      "mevcut `RhythmNextStepPolicy.isClean`. Yeni görev türleri (aralık, derece, akor, dizi, "
      "yürüyüş, dikte) için ölçüt: **karar gerekli** (öneri: aynı 4'te 3; diktede nota başına eşleşme "
      "için ayrı karar).")
    w("7. **Mikrofon kontrollere girmez.** Söyleme adımları ayrı, isteğe bağlı şerittir (§6).")
    w("8. **Kontrol seviyenin yeni öğesini sorar.** Yeni öğe tanıtan her seviyede kontrolün en az bir "
      "bölümü o adımdan gelir; kontrol turunda yeni öğenin gerçekten sorulması ayrıca garanti "
      "edilmeli (soru seçimi yeni geliştirme).")
    w("9. **Dikte pratiktir.** \"Duyduğun notaları klavyeden sırala\" çalışmasıdır; kontrole girmez, "
      "yeterlik sayılmaz. Yeterlik olması için yeri ve ölçütü ayrıca kararlaştırılmalı.")
    w("10. **Derece dili.** Ton her soruda değiştiği için hedef \"Do\" değil \"1. derece\"dir "
      "(Sol majörde 1-3-5 = Sol–Si–Re).")
    w("11. **Yeni akor önce aynı kökte.** Yeni akor, tek sesi değişen eski akorla aynı kökte "
      "karşılaştırılır (Do ↔ Do7: +Si♭; Do maj7 ↔ Do7: Si ↔ Si♭); sonra önceki akorlar seçeneklere döner.")
    w("12. **Bir seviyede en fazla üç havuz büyür**; geri kalan adımlar önceki öğeleri yeni bir eksende "
      "yeniden duyurur.")
    w("")
    w("## 2a. İlk pilot: P1 → P2 Seviye 1")
    w("")
    w("- P1'in bitiş ekranında ana düğme **\"Tam ses ve yarım sese başla\"**; P1'i tekrar etme "
      "seçeneği kalır. Bugün ve Egzersizler aynı paket ve adımdan devam eder.")
    w("- P2 S1 ücretsiz deneme olarak açılır; mevcut dinleme (4'te 3) ve ritim (`isClean`) ölçütleri korunur.")
    w("- **Karar sorusu:** P1'i bitiren öğrenci P2'yi kendi başına buluyor mu, ve ertesi oturumda "
      "**farklı bir başlangıç notasından** çalınan tam ses ile yarım sesi ayırt edebiliyor mu?")
    w("- Gözlem: P1'den devamı bulanlar, ilk aralık sorusunda isteneni anlayanlar, oturum süresi. "
      "P2'nin kalanını açma kararı bu gözleme dayanır.")
    w("- Açık kararlar: aralık kontrolünün ölçütü, P2'nin kalıcı ücretsiz olup olmadığı.")
    w("")
    w("## 3. Program özeti")
    w("")
    w("| # | Paket | Seviyeler | Ne kazandırır | Süre (10 dk/gün) | Erişim |")
    w("|---|---|---|---|---|---|")
    for p in PACKAGES:
        lv = " → ".join(l["title"] for l in p["levels"])
        mark = " *(kodda var)*" if p.get("existing") else ""
        w(f"| P{p['n']} | **{p['title']}**{mark} | {lv} | {p['promise']} | {p['weeks']} hafta | {p['tier']} |")
    w("")
    w("Ücretsiz/Premium ayrımı **öneridir**, karar senin.")
    w("")
    w("## 4. Becerilerin paketlere dağılımı")
    w("")
    w("| Beceri | P1 | P2 | P3 | P4 | P5 | P6 |")
    w("|---|---|---|---|---|---|---|")
    grid = defaultdict(lambda: defaultdict(list))
    for p in PACKAGES:
        for l in p["levels"]:
            for s in l["steps"]:
                lab = KINDS[s["kind"]]["label"]
                if s["new"]:
                    if s["kind"] == "degree":
                        grid[lab][p["n"]].append("+" + "/".join(DEGREE_NAMES[x] for x in s["new"]))
                    elif s["kind"] == "interval":
                        grid[lab][p["n"]].append("+" + "/".join(s["new"]))
                    else:
                        grid[lab][p["n"]].append("+" + "/".join(map(str, s["new"])))
                else:
                    grid[lab][p["n"]].append(AXES[s["axis"]].split(" (")[0].lower())
    for lab, row in grid.items():
        w(f"| {lab} | " + " | ".join("; ".join(row.get(n, [])) or "—" for n in range(1, 7)) + " |")
    w("")
    w("## 5. Paketler, seviyeler, adımlar")
    w("")
    w("Durum: ✅ bugün paket adımı olarak oynatılabilir (`PackageTaskKind`: pitchPair, contour, "
      "rhythm) · 🔧 motor uygulamada var ama paket için **yeni görev türü** gerekir · ⛔ kayıt bekliyor, kapalı.")
    for p in PACKAGES:
        w("")
        mark = " — kodda var, değişmez" if p.get("existing") else ""
        w(f"### P{p['n']} · {p['title']}{mark}")
        w("")
        w(f"*{p['promise']}* · {p['weeks']} hafta · {p['tier']} · paket id `{p['id']}`")
        for l in p["levels"]:
            w("")
            w(f"#### Seviye {l['n']} — {l['title']}")
            w("")
            w(f"Amaç: {l['goal']}")
            w("")
            w("| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |")
            w("|---|---|---|---|---|---|")
            for i, s in enumerate(l["steps"], 1):
                new = ""
                if s["new"]:
                    if s["kind"] == "degree":
                        new = ", ".join(DEGREE_NAMES[x] for x in s["new"])
                    elif s["kind"] == "interval":
                        new = ", ".join(f"{x} ({INTERVAL_NAMES[x]})" for x in s["new"])
                    else:
                        new = ", ".join(map(str, s["new"]))
                w(f"| {i}. {s['title']} | {KINDS[s['kind']]['label']} | {content_text(s)} | "
                  f"{AXES[s['axis']]} | {new or '—'} | {status_text(s)} |")
            notes_here = [s for s in l["steps"] if s.get("note") or s.get("blocked")]
            for s in notes_here:
                w(f"> **{s['title']}:** {s.get('blocked') or s['note']}")
            parts = []
            for part in l["check"]["parts"]:
                s = next(x for x in l["steps"] if x["id"] == part["of"])
                crit = "isClean" if s["kind"] == "rhythm" else (
                    "4'te 3" if KINDS[s["kind"]]["today"] else "karar gerekli")
                parts.append(f"{s['title']} ({crit})")
            w("")
            w(f"**{l['check']['title']}:** " + " + ".join(parts) +
              ". Geçemezsen ilgili adım tekrar önerilir.")
    w("")
    w("## 6. İsteğe bağlı söyleme şeridi (mikrofon, cihazda doğrulanmadı)")
    w("")
    w("Paket ilerlemesini etkilemez, kontrollere girmez; ilgili paket açıldığında önerilir.")
    w("")
    w("| Açıldığı yer | Çalışma | Motor |")
    w("|---|---|---|")
    for s in SING_STRAND:
        b = f" — ⛔ {s['blocked']}" if s.get("blocked") else ""
        w(f"| P{s['after']} sonrası | {s['title']}{b} | {s['engine']} |")
    w("")
    w("### 6a. Ek pratik (zorunlu yolun dışında)")
    w("")
    w("P5'in son seviyesini hafifletmek için buraya taşındı. Paket ilerlemesini etkilemez; "
      "P6 havuzları bunları içermez (9 dizi, 10 derece).")
    w("")
    w("| Açıldığı yer | Çalışma | İçerik |")
    w("|---|---|---|")
    for s in EXTRA_STRAND:
        w(f"| P{s['after']} sonrası | {s['title']} | {s['content']} |")
    w("")
    w("## 7. Egzersizler'deki beceri yollarıyla ilişkisi")
    w("")
    w("Egzersizler'deki beceri yolları (Aralık, Nota, Akor, Dizi, Yürüyüş: \"Yeni: X → Karışık "
      "tekrar → Ara durak\") aynı öğeleri kullanır. Aynı dersi iki isimle iki kez yapmamak için öneri:")
    w("")
    w("- **Paketler ana yol**dur; Bugün ve Egzersizler'deki büyük kart paketten okur (bugün olduğu gibi).")
    w("- Beceri yolları **serbest pratik** olarak kalır. Paket adımı bir öğeyi tanıttığında, beceri "
      "yolundaki aynı \"Yeni: X\" dersi *\"Pakette çalışıldı\"* işaretiyle görünür; yine de açılabilir.")
    w("- Defterler ayrı kalır (PKG-01 kuralı): paket başarısı beceri yolunu, beceri yolu XP'si paketi geçirmez.")
    w("")
    w("## 8. Yeni geliştirme listesi (program böyle yazıldığı için bugün kurulamayan kısımlar)")
    w("")
    w("1. **Yeni `PackageTaskKind` türleri:** `interval`, `degree`, `chord`, `scale`, `progression` "
      "(mevcut quiz motoru, havuz + yön + bölge + süre parametresiyle), `melodicDictation`, `rhythmDictation`.")
    w("2. **Bu türlerin geçme ölçütü** (karar gerekli; öneri 4'te 3).")
    w("3. **Ritim merdiveninde 10 vuruşun noktasız varyantı** (11 vuruş adımı iki ekseni birden değiştiriyor).")
    w("4. **Diktede dinleme sınırı** (P6 S1).")
    w("5. **Karma beceri turu** (aralık + akor + dizi tek turda; P6 S3), önce süresiz sonra süreli.")
    w("6. **Sayaç ses bittikten sonra başlasın.** Bugün `quiz_view.dart` sayacı sesle birlikte başlatıyor.")
    w("7. **Aynı kökte akor karşılaştırması** (P4, P5 akor adımları).")
    w("8. **Sabit başlangıç notalı aralık girişi** (P2 S1: Do–Re♭ ↔ Do–Re); kodda doğrulanmadı.")
    w("9. **Kontrol turunda yeni öğenin sorulmasının garantisi.**")
    w("10. **Kaç ses?** — hazır 2/3/4 sesli piyano kayıtları gelene kadar kapalı ve zorunlu sırada değil.")
    w("11. **Bulgu:** beceri yolundaki \"Birlikte çalınan\" aralık dersi kodda `IntervalDirection.mixed` "
      "kullanıyor; bu her soruda rastgele yukarı/aşağı demek, iki ses aynı anda (armonik) çalınmıyor. "
      "Başlık yanıltıcı; armonik aralık modu da yok. Bu program armonik aralığı kullanmaz.")
    w("")
    w("## 9. Mekanik kontrol sonucu")
    w("")
    for n in notes:
        w(f"- {n}")
    if problems:
        w("- **Sorunlar:**")
        for pr in problems:
            w(f"  - {pr}")
    else:
        w("- Aynı (tür, içerik) çifti iki kez yok; her yeni öğe bir kez tanıtılıyor; "
          "aralık, derece, akor, dizi ve yürüyüş havuzları hiç küçülmüyor; her kontrol "
          "kendi seviyesinin iki adımından oluşuyor; kontrollerde iki eksenli, kapalı, isteğe bağlı "
          "veya dikte adımı yok; yeni öğe tanıtan her seviyenin kontrolü bir yeni öğe adımı içeriyor; "
          "hiçbir adım birden çok ritim deseni toplamıyor; hiçbir seviyede üçten fazla havuz büyümüyor.")
    w("")
    w("## 10. Ekran tasarımı (Envato analizi)")
    w("")
    w("Hesaptaki kitlerin yalnız önizlemelerine bakıldı, dosya indirilmedi:")
    w("")
    w("- **Gamification level map** kitleri: kıvrımlı yol üzerinde düğümler, tamamlananlar işaretli, "
      "aktif düğüm büyük → *paket içi seviye haritası*.")
    w("- **Missions / görev listesi**: kart başına ilerleme çubuğu → *seviye adımları listesi*.")
    w("- **Online Course Apps / Course Detail**: numaralı ders listesi, süre ve kilit → *paket detayı*.")
    w("- Uygulamanın kendi dili korunur (mavi palet, beyaz kartlar, seviye yolu bileşeni).")
    w("")
    w("Taslaktır; eğitimci incelemesi ve kullanıcı kararı olmadan uygulamaya geçmez.")
    return "\n".join(L) + "\n"


def main():
    problems, notes = run_checks()
    data = dict(kinds=KINDS, axes=AXES, packages=PACKAGES, sing=SING_STRAND, extra=EXTRA_STRAND,
                checks=dict(problems=problems, notes=notes),
                intervalNames=INTERVAL_NAMES,
                degreeNames={str(k): v for k, v in DEGREE_NAMES.items()})
    for p in PACKAGES:
        for l in p["levels"]:
            for s in l["steps"]:
                s["contentText"] = content_text(s).replace("`", "")
                s["status"] = ("blocked" if s.get("blocked") else
                               "today" if KINDS[s["kind"]]["today"] else "new-kind")
    with open(os.path.join(HERE, "program.json"), "w") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    with open(os.path.join(HERE, "program-data.js"), "w") as f:
        f.write("window.PROGRAM = " + json.dumps(data, ensure_ascii=False) + ";\n")
    import re
    html_path = os.path.join(HERE, "index.html")
    if os.path.exists(html_path):
        html = open(html_path).read()
        blob = "window.PROGRAM = " + json.dumps(data, ensure_ascii=False).replace("</", "<\\/") + ";"
        html = re.sub(r'(<script id="program-data">).*?(</script>)',
                      lambda m: m.group(1) + blob + m.group(2), html, count=1, flags=re.S)
        open(html_path, "w").write(html)
    md = write_md(problems, notes)
    with open(os.path.join(ROOT, "docs", "product", "PAKET_PROGRAMI_2026-12-03.md"), "w") as f:
        f.write(md)
    for n in notes:
        print(n)
    if problems:
        print("SORUNLAR:")
        for pr in problems:
            print(" -", pr)
        sys.exit(1)
    print("Kontroller geçti.")


if __name__ == "__main__":
    main()
