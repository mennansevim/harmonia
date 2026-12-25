"""Vocalart açılışı için özgün piyano melodileri (2026-12-25).

Ses: yalnız assets/audio/piano/notes (sahibinin kendi piyano kaydı). Yalnız beyaz
tuşlar; perde kaydırma yok. Ezgi ve armoni bu dosyada sıfırdan yazıldı; açılıştaki
koro kaydından ses, ezgi ya da akor dizisi alınmadı. Salon yankısı yapay efekttir.
Çalıştır: python uret.py  (numpy, scipy ve ffmpeg gerekir)
"""
import os, subprocess, warnings
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve
warnings.filterwarnings('ignore')
HERE = os.path.dirname(os.path.abspath(__file__))
NOTES = os.path.join(HERE, '../../assets/audio/piano/notes/')
SR = 48000

# (başlangıç sn, nota, kuvvet 0-1, susturma sn ya da None = kendi sönüşü)
ESERLER = {
    # Do majör: C(add9) -> Am7 -> G/B -> C. Ezgi: Sol La Sol | Re Si | Do Mi Sol
    'a-sabah-uzun': (9.0, [
        (0.80, 'C3', .62, 3.55), (1.28, 'G3', .50, 3.55), (1.76, 'D4', .52, 3.55),
        (2.26, 'E4', .54, 3.55), (2.77, 'G4', .72, 3.60),
        (3.50, 'A2', .60, 4.80), (3.50, 'A4', .76, 4.15), (3.74, 'E3', .42, 4.80),
        (3.98, 'C4', .44, 4.80), (4.10, 'G4', .62, 4.80),
        (4.74, 'B2', .60, 6.05), (4.74, 'D5', .82, 5.50), (4.98, 'G3', .42, 6.05),
        (5.22, 'D4', .44, 6.05), (5.46, 'B4', .60, 6.10),
        (6.04, 'C3', .62, None), (6.04, 'C5', .74, None), (6.30, 'G3', .42, None),
        (6.56, 'E4', .46, None), (6.82, 'E5', .54, None), (7.20, 'G5', .34, None)]),
    'a-sabah-kisa': (3.5, [
        (0.05, 'B2', .56, .80), (0.05, 'D5', .78, .82), (0.30, 'G3', .40, .80),
        (0.78, 'C3', .62, None), (0.78, 'C5', .74, None), (0.98, 'G3', .42, None),
        (1.18, 'E4', .46, None), (1.38, 'E5', .54, None), (1.68, 'G5', .34, None)]),
    # La minör: Am(add9) -> Dm7 -> G(add9), açık biter. Ezgi: Mi Si La | Do La | Re La Si
    'b-kiyi-uzun': (9.0, [
        (0.80, 'A2', .62, 3.60), (1.28, 'E3', .48, 3.60), (1.76, 'B3', .50, 3.60),
        (2.02, 'C4', .46, 3.60), (2.26, 'E4', .62, 3.60), (2.77, 'B4', .78, 3.30),
        (3.24, 'A4', .64, 3.65),
        (3.72, 'D3', .60, 5.40), (3.72, 'C5', .80, 4.72), (3.96, 'A3', .42, 5.40),
        (4.20, 'F4', .48, 5.40), (4.68, 'A4', .60, 5.45),
        (5.40, 'G2', .62, None), (5.40, 'D5', .78, 6.40), (5.66, 'D3', .44, None),
        (5.92, 'B3', .46, None), (6.36, 'A4', .58, 7.05), (6.96, 'B4', .56, None),
        (7.30, 'D5', .34, None)]),
    'b-kiyi-kisa': (3.5, [
        (0.05, 'G2', .62, None), (0.05, 'D5', .76, .86), (0.28, 'D3', .44, None),
        (0.52, 'B3', .46, None), (0.82, 'A4', .58, 1.40), (1.32, 'B4', .56, None),
        (1.62, 'D5', .34, None)]),
}

_c = {}
def nota(ad):
    if ad not in _c:
        sr, x = wavfile.read(NOTES + ad + '.wav'); assert sr == SR
        x = x / 32768
        i = np.argmax(abs(x) > .05 * abs(x).max())
        x = x[max(0, i - 240):].copy()
        x /= np.sqrt((x[:SR // 2] ** 2).mean())      # kayıtların gürlüğünü eşitle
        n = 240; x[:n] *= .5 - .5 * np.cos(np.pi * np.arange(n) / n)
        n = int(.5 * SR); x[-n:] *= .5 + .5 * np.cos(np.pi * np.arange(n) / n)
        _c[ad] = x
    return _c[ad]

def calis(sure, notalar):
    N = int((sure + 1) * SR); out = np.zeros((N, 2))
    for t, ad, kuvvet, sus in notalar:
        x = nota(ad).copy()
        if sus is not None:                            # pedal/parmak bırakma
            h = int((sus - t) * SR); r = int(.30 * SR)
            if h < len(x):
                x = x[:h + r]; k = len(x) - h
                x[h:] *= .5 + .5 * np.cos(np.pi * np.arange(k) / r)
        # yumuşak vuruş daha koyu tınlar
        x = sosfilt(butter(1, 1400 + 5200 * kuvvet, fs=SR, output='sos'), x)
        midi = 12 * (int(ad[1]) + 1) + dict(C=0, D=2, E=4, F=5, G=7, A=9, B=11)[ad[0]]
        p = np.clip((midi - 60) / 60, -.35, .35)       # hafif stereo
        s = int(t * SR); e = min(N, s + len(x)); y = x[:e - s] * kuvvet ** 1.6
        out[s:e, 0] += y * np.cos((p + .5) * np.pi / 2)
        out[s:e, 1] += y * np.sin((p + .5) * np.pi / 2)
    rng = np.random.default_rng(12); L = int(1.8 * SR); tt = np.arange(L) / SR
    ir = rng.standard_normal((L, 2)) * np.exp(-tt / .38)[:, None]
    ir[:int(.018 * SR)] = 0
    ir = sosfilt(butter(2, [220, 3800], 'band', fs=SR, output='sos'), ir, axis=0)
    ir /= np.sqrt((ir ** 2).sum(0))
    wet = np.stack([fftconvolve(out[:, c], ir[:, c])[:N] for c in (0, 1)], 1)
    out = (out + .22 * wet)[:int(sure * SR)]
    n = int((1.3 if sure > 5 else .9) * SR)
    out[-n:] *= (.5 + .5 * np.cos(np.pi * np.arange(n) / n))[:, None]
    return out / abs(out).max() * .7

def lufs(yol):
    s = subprocess.run(['ffmpeg', '-hide_banner', '-i', yol, '-af', 'ebur128=peak=true', '-f', 'null', '-'],
                       capture_output=True, text=True).stderr.split('Summary')[-1]
    g = lambda k: float(s.split(k)[1].split()[0]); return g('I:'), g('Peak:')

if __name__ == '__main__':
    for ad, (sure, notalar) in ESERLER.items():
        w, m = f'{HERE}/{ad}.wav', f'{HERE}/{ad}.mp3'
        x = calis(sure, notalar)
        wavfile.write(w, SR, (x * 32767).astype(np.int16))
        x = x * 10 ** ((-19.7 - lufs(w)[0]) / 20)      # şimdiki açılış sesiyle aynı gürlük
        assert abs(x).max() < .98, (ad, abs(x).max())
        wavfile.write(w, SR, (x * 32767).astype(np.int16))
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', w, '-ar', '44100', '-b:a', '192k', m], check=True)
        os.remove(w)
        print(ad, 'LUFS %.1f tepe %.1f dB' % lufs(m), '%.0f KB' % (os.path.getsize(m) / 1024))
