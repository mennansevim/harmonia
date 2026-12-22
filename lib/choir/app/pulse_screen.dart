import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';

import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/capture_quality.dart';
import '../../domain/lang.dart';
import '../../infrastructure/audio/audio_route_mapping.dart';
import '../../infrastructure/audio/click_track.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../../trainer/app/scope.dart';
import '../../trainer/koro/clap_rhythm.dart'
    show ClapListener, ClapInterruptionSource, MicClapListener;
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/kit.dart';
import '../domain/pulse_measure.dart';

/// Where the sound goes, for the Bluetooth note. Device-unverified mapping.
typedef RouteProbe = Future<AudioRouteSnapshot> Function();

Future<AudioRouteSnapshot> _systemRoute() async {
  final devices = await (await AudioSession.instance).getDevices();
  return routeFromDevices(devices, activeRouteReported: Platform.isIOS);
}

/// Silence before the first click, so the clip does not start clipped.
const pulseLeadInMs = 300;

/// Beats the guided drills run: four bars of four.
const guidedPulseBeats = 16;

String pulseTitle(PulseDrill d) => switch (d) {
  PulseDrill.attack => tr('Metronoma atak', 'Attack on the click'),
  PulseDrill.count => tr('Sayarak söyle', 'Sing the count'),
  PulseDrill.inner => tr('İç tempo (tıksız)', 'Inner tempo (no click)'),
};

String pulseSubtitle(PulseDrill d) => switch (d) {
  PulseDrill.attack => tr(
    'Her tıkla kısa bir "ta" · mikrofonsuz',
    'A short "ta" on each click · no microphone',
  ),
  PulseDrill.count => tr(
    'Vuruşları sayarak söyle · mikrofonsuz',
    'Sing the beat numbers · no microphone',
  ),
  PulseDrill.inner => tr(
    'Tıklar susunca devam et · deneysel ölçüm',
    'Keep going when the clicks stop · experimental reading',
  ),
};

enum _Step { setup, clicks, silent, result, denied }

/// One pulse drill (KORO-EX-01 Faz 2b). [PulseDrill.attack] and
/// [PulseDrill.count] play clicks with the microphone off. In
/// [PulseDrill.inner] the microphone opens only after the last click and
/// reads the next [innerSilentBeats] beats; the reading is shown and then
/// dropped: no score, no history, no skill axis, no level.
class ChoirPulseScreen extends StatefulWidget {
  const ChoirPulseScreen({
    super.key,
    required this.drill,
    this.listener,
    this.player,
    this.routeProbe,
  });

  final PulseDrill drill;
  final ClapListener? listener;
  final ReferenceClipPlayer? player;
  final RouteProbe? routeProbe;

  @override
  State<ChoirPulseScreen> createState() => _ChoirPulseScreenState();
}

class _ChoirPulseScreenState extends State<ChoirPulseScreen>
    with WidgetsBindingObserver {
  var _step = _Step.setup;
  var _bpm = pulseTempos[1];
  var _beat = -1;
  var _run = 0;
  AudioRouteKind? _output;
  ReferenceClipPlayer? _player;
  ClapListener? _ear;
  final _timers = <Timer>[];
  final _onsets = <int>[];
  PulseReading? _reading;
  bool _playbackFailed = false;
  bool _cleanupFailed = false;
  bool _starting = false;
  bool _active = true;
  Future<void> _earTail = Future.value();
  Future<void>? _cleanup;
  StreamSubscription<AudioLabInterruption>? _interruptions;

  PulseDrill get _drill => widget.drill;
  bool get _measured => _drill == PulseDrill.inner;
  int get _beatMs => (60000 / _bpm).round();
  int get _clickBeats => _measured ? innerClickBeats : guidedPulseBeats;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_probeRoute());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive && _starting) return;
    _active = state == AppLifecycleState.resumed;
    if (!_active) _interrupt();
  }

  Future<T> _earCommand<T>(Future<T> Function() action) {
    final result = _earTail.then((_) => action());
    _earTail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  void _interrupt() {
    if (!mounted || _cleanup != null) return;
    if (!_starting && _step != _Step.clicks && _step != _Step.silent) return;
    ++_run;
    _cancelTimers();
    setState(() {
      _step = _Step.setup;
      _playbackFailed = true;
      _reading = null;
      _onsets.clear();
      _beat = -1;
    });
    _cleanup = _releaseTurn()
        .catchError((Object _) {
          _cleanupFailed = true;
        })
        .whenComplete(() {
          _cleanup = null;
          if (mounted) setState(() {});
        });
  }

  Future<void> _releaseTurn() async {
    try {
      await _player?.stop();
    } finally {
      await _earCommand(() async => _ear?.stop());
    }
  }

  Future<void> _probeRoute() async {
    try {
      final route = await (widget.routeProbe ?? _systemRoute)();
      if (mounted) setState(() => _output = route.output);
    } catch (_) {
      // No note without a route; nothing is measured from it.
    }
  }

  bool get _bluetooth =>
      _output == AudioRouteKind.bluetooth || _output == AudioRouteKind.airPlay;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _interruptions?.cancel().ignore();
    _run++;
    _cancelTimers();
    _player?.close().ignore();
    final ear = _ear;
    if (ear != null) {
      final cleanup = _cleanup ?? Future<void>.value();
      cleanup
          .then(
            (_) => _earCommand(() async {
              try {
                await ear.stop();
              } finally {
                await ear.close();
              }
            }),
          )
          .ignore();
    }
    super.dispose();
  }

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  void _after(int ms, void Function() action) =>
      _timers.add(Timer(Duration(milliseconds: ms), action));

  Future<PlaybackHandle?> _playClicks() async {
    final sound =
        (TrainerScope.maybeRead(context)?.liveAudio ?? true) ||
        widget.player != null;
    if (!sound) {
      // Silent preview may animate guided drills, not open a real microphone.
      return _measured ? null : PlaybackHandle(Future<void>.value());
    }
    try {
      _player ??=
          widget.player ??
          JustAudioClipPlayer(
            requireNaturalCompletion: true,
            naturalCompletionTimeout: const Duration(seconds: 25),
          );
      final onsets = [
        for (var i = 0; i < _clickBeats; i++) pulseLeadInMs + i * _beatMs,
      ];
      final handle = await _player!.playWav(renderClickTrack(onsets).encode());
      handle.completed.ignore();
      return handle;
    } catch (_) {
      return null;
    }
  }

  Future<void> _start() async {
    if (!_active ||
        _cleanup != null ||
        _starting ||
        _cleanupFailed ||
        _step == _Step.clicks ||
        _step == _Step.silent) {
      return;
    }
    _starting = true;
    final run = ++_run;
    _cancelTimers();
    if (_measured) {
      final ear = _ear ??= widget.listener ?? MicClapListener();
      if (ear is ClapInterruptionSource) {
        _interruptions ??= (ear as ClapInterruptionSource).interruptions.listen(
          (_) => _interrupt(),
          onError: (Object _) => _interrupt(),
        );
      }
      bool granted;
      try {
        granted = await _earCommand(ear.requestPermission);
      } catch (_) {
        granted = false;
      } finally {
        _starting = false;
      }
      if (!mounted || run != _run) return;
      if (!granted) {
        setState(() => _step = _Step.denied);
        return;
      }
    }
    setState(() {
      _playbackFailed = false;
      _step = _Step.clicks;
      _beat = -1;
      _onsets.clear();
      _reading = null;
    });
    _starting = false;
    final handle = await _playClicks();
    if (!mounted || run != _run) return;
    if (handle == null) {
      await _rejectPlayback(run);
      return;
    }
    for (var i = 0; i < _clickBeats; i++) {
      _after(pulseLeadInMs + i * _beatMs, () {
        if (mounted && run == _run) setState(() => _beat = i);
      });
    }
    final lastClick = pulseLeadInMs + (_clickBeats - 1) * _beatMs;
    // Keep the beat animation, but elapsed UI time is not playback evidence.
    _after(lastClick + (_measured ? _beatMs ~/ 2 : _beatMs), () async {
      try {
        await handle.completed;
      } catch (_) {
        await _rejectPlayback(run);
        return;
      }
      if (!mounted || run != _run) return;
      if (_measured) {
        await _listen(run);
      } else {
        setState(() => _step = _Step.result);
      }
    });
  }

  Future<void> _rejectPlayback(int run) async {
    if (!mounted || run != _run) return;
    _cancelTimers();
    try {
      await _player?.stop();
    } catch (_) {
      _cleanupFailed = true;
    }
    if (mounted && run == _run) {
      setState(() {
        _step = _Step.setup;
        _playbackFailed = true;
      });
    }
  }

  Future<void> _listen(int run) async {
    if (!mounted || run != _run) return;
    // Keep the click state until the native microphone is actually open.
    final ear = _ear!;
    try {
      await _earCommand(() async {
        if (!mounted || run != _run) return;
        await ear.start((ms) {
          if (mounted && run == _run && _step == _Step.silent) _onsets.add(ms);
        });
      });
    } catch (_) {
      if (mounted && run == _run) _interrupt();
      return;
    }
    if (!mounted || run != _run) return;
    setState(() => _step = _Step.silent);
    final window = innerSilentBeats * _beatMs;
    _after(window, () async {
      if (!mounted || run != _run) return;
      final heard = [
        for (final o in _onsets)
          if (o <= window) o,
      ];
      // Stop before showing a result or allowing another attempt.
      try {
        await _earCommand(ear.stop);
      } catch (_) {
        if (mounted && run == _run) {
          setState(() {
            _cleanupFailed = true;
            _step = _Step.setup;
            _onsets.clear();
          });
        }
        return;
      }
      if (!mounted || run != _run) return;
      setState(() {
        _reading = readInnerPulse(heard, targetBpm: _bpm);
        _onsets
          ..clear()
          ..addAll(heard);
        _step = _Step.result;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              category: tr('RİTİM', 'RHYTHM'),
              title: pulseTitle(_drill),
              onBack: () => Navigator.of(context).pop(),
              progress: switch (_step) {
                _Step.setup || _Step.denied => 0,
                _Step.clicks => 0.4,
                _Step.silent => 0.7,
                _Step.result => 1,
              },
              chips: [
                ExerciseChip(
                  tr(
                    'Taslak · eğitimci onayı bekliyor',
                    'Draft · awaiting educator review',
                  ),
                  key: const Key('pulse_draft_label'),
                  warn: true,
                ),
                ExerciseChip(
                  _measured
                      ? tr(
                          'Deneysel · ölçüm doğrulanmadı',
                          'Experimental · unverified',
                        )
                      : tr('Mikrofon kapalı', 'Microphone off'),
                  key: const Key('pulse_mode_label'),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: switch (_step) {
                  _Step.setup => _setup(),
                  _Step.clicks => _clicks(),
                  _Step.silent => _silent(),
                  _Step.result => _result(),
                  _Step.denied => _denied(),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _how => switch (_drill) {
    PulseDrill.attack => tr(
      'Rahat bir notada, her tıkla birlikte kısa ve net bir "ta" söyle. '
          'Sesi tıkla aynı anda başlat, hemen bırak.',
      'On a comfortable note, sing a short, clear "ta" with each click. '
          'Start it with the click and let go at once.',
    ),
    PulseDrill.count => tr(
      'Rahat bir notada vuruşları sayarak söyle: "bir, iki, üç, dört". '
          'Her sayı tıkla başlasın.',
      'On a comfortable note, sing the beat numbers: "one, two, three, '
          'four". Start each number with the click.',
    ),
    PulseDrill.inner => tr(
      'İlk ölçüyü dinle. İkinci ölçüde her tıkla kısa bir "ta" söyleyerek '
          'katıl. Tıklar susunca aynı tempoda $innerSilentBeats vuruş daha '
          'devam et.',
      'Listen to the first bar. Join in the second with a short "ta" on '
          'each click. When the clicks stop, keep going for '
          '$innerSilentBeats more beats at the same tempo.',
    ),
  };

  String get _why => switch (_drill) {
    PulseDrill.attack => tr(
      'Mikrofon kapalı. Girişin tıka denk gelip gelmediğini ölçmek için '
          'cihazın ses gecikmesi doğrulanmalı; o zamana kadar ölçülmüyor.',
      'Microphone off. Telling whether an entry met the click needs the '
          "device's audio delay validated; until then it is not measured.",
    ),
    PulseDrill.count => tr(
      'Mikrofon kapalı; bu çalışma ölçülmüyor.',
      'Microphone off; this drill is not measured.',
    ),
    PulseDrill.inner => tr(
      'Mikrofon yalnız tıklar sustuktan sonra açılır ve kayıt tutmaz. '
          'Sonuç yalnız ekranda gösterilir: puan değildir, saklanmaz.',
      'The microphone opens only after the clicks stop and keeps no '
          'recording. The reading is only shown: not a score, not stored.',
    ),
  };

  Widget _setup() => Column(
    key: const Key('pulse_setup'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(_how, style: TT.body),
      const SizedBox(height: 10),
      Text(_why, key: const Key('pulse_why'), style: TT.small),
      if (_bluetooth) ...[
        const SizedBox(height: 10),
        Row(
          key: const Key('pulse_bluetooth'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Ic.info, size: 18, color: TC.warn),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _measured
                    ? tr(
                        'Bluetooth kulaklıkta tıklar gecikmeli duyulabilir. '
                            'Sesin gerçekten bittiği an cihazda doğrulanmadı.',
                        'Bluetooth may delay the clicks. The actual audible '
                            'end has not been validated on the device.',
                      )
                    : tr(
                        'Bluetooth kulaklıkta tıklar gecikmeli duyulur. '
                            'Kablolu kulaklık ya da hoparlör daha iyi.',
                        'Clicks reach Bluetooth headphones late. Wired '
                            'headphones or the speaker work better.',
                      ),
                style: TT.small,
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 16),
      Text(tr('Tempo', 'Tempo'), style: TT.h3),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final t in pulseTempos)
            OptionChip(
              key: Key('pulse_tempo_$t'),
              label: tr('$t vuruş/dk', '$t bpm'),
              selected: _bpm == t,
              onTap: () => setState(() => _bpm = t),
            ),
        ],
      ),
      const SizedBox(height: 20),
      if (_cleanupFailed || _playbackFailed)
        Text(
          _cleanupFailed
              ? tr(
                  'Ses kaynakları kapatılamadı. Ekranı kapatıp yeniden aç.',
                  'Audio cleanup failed. Close and reopen this screen.',
                )
              : tr(
                  'Dinleme tamamlanmadı. Yeniden dene.',
                  'Playback did not finish. Try again.',
                ),
          style: TT.small,
        ),
      BigButton(
        key: const Key('pulse_start'),
        label: tr('Başla', 'Start'),
        onPressed: _cleanupFailed ? null : _start,
      ),
    ],
  );

  List<String> get _countWords => [
    tr('bir', 'one'),
    tr('iki', 'two'),
    tr('üç', 'three'),
    tr('dört', 'four'),
  ];

  Widget _clicks() {
    final inBar = _beat < 0 ? -1 : _beat % 4;
    final bar = _beat < 0 ? 0 : _beat ~/ 4 + 1;
    final cue = switch (_drill) {
      PulseDrill.inner when bar <= 1 => tr('Dinle', 'Listen'),
      PulseDrill.inner => tr('Katıl: "ta"', 'Join in: "ta"'),
      PulseDrill.attack => '"ta"',
      PulseDrill.count => inBar < 0 ? '' : _countWords[inBar],
    };
    return Column(
      key: const Key('pulse_clicks'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Text(
          cue,
          key: const Key('pulse_cue'),
          textAlign: TextAlign.center,
          style: TT.h1,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                key: Key('pulse_dot_$i'),
                width: 28,
                height: 28,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == inBar ? TC.primary : TC.primarySoft,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          bar == 0
              ? ''
              : tr(
                  'Ölçü $bar / ${_clickBeats ~/ 4}',
                  'Bar $bar / ${_clickBeats ~/ 4}',
                ),
          textAlign: TextAlign.center,
          style: TT.small,
        ),
      ],
    );
  }

  /// No beat is drawn here: a moving pulse would give the tempo away.
  Widget _silent() => Column(
    key: const Key('pulse_silent'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 24),
      Text(
        tr('Devam et', 'Keep going'),
        textAlign: TextAlign.center,
        style: TT.h1,
      ),
      const SizedBox(height: 12),
      Text(
        tr(
          'Aynı tempoda $innerSilentBeats vuruş. Mikrofon dinliyor.',
          '$innerSilentBeats beats at the same tempo. The microphone is on.',
        ),
        textAlign: TextAlign.center,
        style: TT.small,
      ),
    ],
  );

  String _num(double v) {
    final s = v.toStringAsFixed(1);
    return tr(s.replaceAll('.', ','), s);
  }

  Widget _line(String key, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      key: Key(key),
      children: [
        Expanded(child: Text(label, style: TT.body)),
        Text(value, style: TT.h3),
      ],
    ),
  );

  Widget _result() {
    final r = _reading;
    return Column(
      key: const Key('pulse_result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_measured)
          Text(
            tr(
              'Bitti. Mikrofon kapalıydı; ölçüm yapılmadı.',
              'Done. The microphone was off; nothing was measured.',
            ),
            key: const Key('pulse_unmeasured'),
            style: TT.body,
          )
        else if (r == null)
          Text(
            tr(
              'Yeterli vuruş duyulmadı (duyulan ${_onsets.length}, en az '
                  '$pulseMinOnsets gerekiyor). Tempo gösterilmiyor. Kısa ve '
                  'vurgulu bir "ta" dene.',
              'Too few beats heard (${_onsets.length}, at least '
                  '$pulseMinOnsets needed). No tempo is shown. Try a short, '
                  'clear "ta".',
            ),
            key: const Key('pulse_too_few'),
            style: TT.body,
          )
        else ...[
          _line(
            'pulse_target',
            tr('Hedef tempo', 'Target tempo'),
            tr('$_bpm vuruş/dk', '$_bpm bpm'),
          ),
          _line(
            'pulse_sung',
            tr('Senin tempon', 'Your tempo'),
            '${_num(r.sungBpm)} (${r.driftBpm >= 0 ? '+' : '−'}'
                '${_num(r.driftBpm.abs())})',
          ),
          _line(
            'pulse_spread',
            tr('Vuruşların dağılması', 'Beat spread'),
            tr('±${r.spreadMs.round()} ms', '±${r.spreadMs.round()} ms'),
          ),
          _line(
            'pulse_heard',
            tr('Duyulan vuruş', 'Beats heard'),
            r.skipped == 0
                ? '${r.heard}'
                : tr(
                    '${r.heard} · ${r.skipped} boş',
                    '${r.heard} · ${r.skipped} gaps',
                  ),
          ),
        ],
        if (_measured) ...[
          const SizedBox(height: 8),
          Text(
            tr(
              'Deneysel: vuruşları alkış için yazılmış bir okuyucu buluyor; '
                  'sesle ve cihazda doğrulanmadı. Puan değildir, '
                  'kaydedilmez.',
              'Experimental: the beats are found by a reader written for '
                  'claps, not validated on voice or on a device. Not a score, '
                  'not stored.',
            ),
            key: const Key('pulse_unverified'),
            style: TT.small,
          ),
        ],
        const SizedBox(height: 20),
        BigButton(
          key: const Key('pulse_again'),
          label: tr('Tekrar', 'Again'),
          onPressed: _start,
        ),
        TextLink(
          tr('Kapat', 'Close'),
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _denied() => Column(
    key: const Key('pulse_denied'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        tr(
          'Mikrofon izni yok ya da mikrofon açılamadı; ölçüm yapılmadı. '
              'İzni ayarlardan verebilirsin.',
          'No microphone permission or the microphone did not open; '
              'nothing was measured. You can allow it in settings.',
        ),
        style: TT.body,
      ),
      const SizedBox(height: 16),
      TextLink(tr('Kapat', 'Close'), onTap: () => Navigator.of(context).pop()),
    ],
  );
}
