import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/ui/stage_tone.dart';
import '../../application/mic_check_session.dart';
import '../../application/microphone_permission_recovery.dart';
import '../../domain/audio/mic_check.dart';
import '../../domain/lang.dart';
import '../../infrastructure/audio/plugin_audio_lab_backend.dart';
import '../../infrastructure/permissions/permission_handler_microphone_recovery.dart';
import '../app/scope.dart';
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart' show ExercisePage;
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/shrink_or_scroll.dart' show HeldRoom;
import 'voice_scene.dart';

/// Short label of a finished check, e.g. for the onboarding card.
String micCheckStatusLabel(MicCheckStatus status) => switch (status) {
  MicCheckStatus.ready => tr('Mikrofon hazır', 'Microphone ready'),
  MicCheckStatus.noisyRoom => tr('Ortam gürültülü', 'The room is noisy'),
  MicCheckStatus.tooQuiet => tr('Ses çok kısık', 'Your voice is too quiet'),
  MicCheckStatus.tooLoud => tr('Ses çok yüksek', 'Too loud'),
  MicCheckStatus.permissionDenied => tr(
    'Mikrofon izni yok',
    'No microphone permission',
  ),
  MicCheckStatus.notMeasured => tr('Ölçülemedi', 'Not measured'),
};

MicCheckController _mobileController() =>
    MicCheckController(backend: PluginAudioLabBackend());

/// MIC-01 screen: is the voice picked up clearly, is the room quiet? Opened
/// from onboarding and Settings. Pops with the last [MicCheckStatus] (or
/// null). Nothing here is a score; a failed check is "not counted".
class MicCheckScreen extends StatefulWidget {
  const MicCheckScreen({super.key, this.controllerFactory, this.recovery});

  /// Test seam. Defaults to the device microphone when live audio is on.
  final MicCheckController Function()? controllerFactory;
  final MicrophonePermissionRecovery? recovery;

  @override
  State<MicCheckScreen> createState() => _MicCheckScreenState();
}

class _MicCheckScreenState extends State<MicCheckScreen>
    with WidgetsBindingObserver {
  MicCheckController? _controller;
  bool _unavailable = false;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The foreground OS permission sheet may temporarily inactivate iOS.
    final controller = _controller;
    if (state == AppLifecycleState.inactive &&
        controller?.phase == MicCheckPhase.permission) {
      return;
    }
    _active = state == AppLifecycleState.resumed;
    if (!_active && controller?.isRunning == true) {
      unawaited(controller!.cancel());
    }
  }

  MicCheckController? _ensure() {
    if (_controller != null || _unavailable) return _controller;
    final factory =
        widget.controllerFactory ??
        (TrainerScope.read(context).liveAudio ? _mobileController : null);
    try {
      if (factory == null) throw UnsupportedError('No live audio');
      _controller = factory()..addListener(_changed);
    } catch (_) {
      _unavailable = true;
    }
    return _controller;
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _start() async {
    if (!_active) return;
    final controller = _ensure();
    if (controller == null) {
      setState(() {});
      return;
    }
    await controller.start();
  }

  Future<void> _openSettings() async {
    try {
      await (widget.recovery ?? const PermissionHandlerMicrophoneRecovery())
          .openAppSettings();
    } catch (_) {
      // The page already spells out the manual path to the setting.
    }
  }

  void _done() => Navigator.of(context).pop(_controller?.result?.status);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller
      ?..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<MicCheckStatus?>(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _done();
    },
    child: ExercisePage(
      tone: StageTone.voice,
      header: ExerciseHeader(
        title: tr('Mikrofon testi', 'Microphone check'),
        category: tr('Hazırla · Ses', 'Prepare · Voice'),
        onBack: _done,
      ),
      body: _page(),
      pinned: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
          child: _actions(),
        ),
      ],
    ),
  );

  Widget _page() {
    final c = _controller;
    final phase = c?.phase ?? MicCheckPhase.idle;
    final result = phase == MicCheckPhase.finished ? c?.result : null;
    final recording =
        phase == MicCheckPhase.silence || phase == MicCheckPhase.voice;
    final level = recording && c != null && c.hasLevel;
    final said = result == null
        ? _phaseWords(phase, unavailable: _unavailable)
        : null;
    final copy = result == null ? null : _resultCopy(result);
    final running = [
      for (final p in MicCheckPhase.values) _phaseWords(p, unavailable: false),
    ];
    final words = [for (final r in running) r.$1];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
          child: _Steps(phase: phase),
        ),
        Expanded(
          child: HeldStagePage(
            room: 130,
            stage: JellyStage(
              key: result == null
                  ? null
                  : Key('mic_check_result_${result.status.name}'),
              caps: tr(
                'Sesin net geliyor mu?',
                'Is your voice coming through?',
              ),
              title: said?.$1 ?? copy!.$1,
              titleKey: const Key('mic_check_status'),
              titleRoom: heldWords(context, words),
              titleSize: stageTitleSize(context, [
                ...words,
                ?copy?.$1,
              ], most: compactStage(context) ? 19 : 22),
              text:
                  said?.$2 ??
                  (result!.isReady
                      ? copy!.$2.first
                      : tr(
                          'Sayılmadı · puan değil',
                          'Not counted · not a score',
                        )),
              textKey: result != null && !result.isReady
                  ? const Key('mic_check_not_counted')
                  : null,
              textRoom: result == null
                  ? heldWords(context, [for (final r in running) r.$2])
                  : const [],
              minScene: compactStage(context) ? 150 : 190,
              scene: VoiceScene(
                mood: _unavailable || result != null && !result.isReady
                    ? VoiceMood.unmeasured
                    : switch (phase) {
                        MicCheckPhase.silence => VoiceMood.hush,
                        MicCheckPhase.getReady => VoiceMood.ready,
                        MicCheckPhase.voice => VoiceMood.sing,
                        MicCheckPhase.assessing => VoiceMood.think,
                        _ => VoiceMood.rest,
                      },
                levelDb: level ? c.level : null,
              ),
              // The result needs no meter: its room goes to what to do next.
              band: result != null
                  ? null
                  : HeldRoom(
                      visible: level,
                      child: StageLevel(
                        db: level ? c.level : null,
                        note: tr(
                          'Yalnız gösterge; sonuç kayıttan hesaplanır.',
                          'An indicator only; the result is computed from the recording.',
                        ),
                      ),
                    ),
            ),
            below: [
              const SizedBox(height: 12),
              if (result != null) ...[
                _ResultNotes(
                  result: result,
                  tips: result.isReady ? copy!.$2.sublist(1) : copy!.$2,
                ),
                const SizedBox(height: 10),
              ] else if (phase == MicCheckPhase.idle && !_unavailable) ...[
                Text(
                  tr(
                    'Önce birkaç saniye sessiz kalırsın, sonra rahat bir "yaa" söylersin. '
                        'Ortam gürültüsünü ve sesinin ne kadar net alındığını görürsün.',
                    'First stay quiet for a few seconds, then sing an easy "yah". '
                        'You see the room noise and how clearly your voice comes through.',
                  ),
                  textAlign: TextAlign.center,
                  style: TT.body,
                ),
                const SizedBox(height: 8),
              ],
              Text(
                tr(
                  'Puan değil; yalnız kayıt koşulunu gösterir. Kayıtlar cihazdan çıkmaz '
                      've ölçümden hemen sonra silinir.',
                  'Not a score; it only shows the recording conditions. Recordings stay '
                      'on the device and are deleted right after measuring.',
                ),
                textAlign: TextAlign.center,
                style: TT.small,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    final c = _controller;
    final running = c != null && c.isRunning;
    final result = running ? null : c?.result;
    final denied = result?.status == MicCheckStatus.permissionDenied;
    final again = result?.isReady == true || denied;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (running)
          BigButton(
            key: const Key('mic_check_cancel'),
            label: tr('Durdur', 'Stop'),
            icon: Ic.circleStop,
            onPressed: c.cancel,
          )
        else if (denied)
          BigButton(
            key: const Key('mic_check_settings'),
            label: tr('Ayarları aç', 'Open Settings'),
            icon: Ic.settings2,
            onPressed: _openSettings,
          )
        else if (result?.isReady == true)
          BigButton(
            key: const Key('mic_check_done'),
            label: tr('Devam', 'Continue'),
            onPressed: _done,
          )
        else
          BigButton(
            key: const Key('mic_check_start'),
            label: result == null
                ? tr('Testi başlat', 'Start the check')
                : tr('Tekrar dene', 'Try again'),
            icon: Ic.mic,
            onPressed: _unavailable || c?.canStart == false ? null : _start,
          ),
        // Its room stays while the check runs, so the stage never moves.
        HeldRoom(
          visible: !running,
          child: TextLink(
            again
                ? tr('Tekrar dene', 'Try again')
                : tr('Şimdilik geç', 'Skip for now'),
            key: running ? null : const Key('mic_check_secondary'),
            onTap: again ? _start : _done,
          ),
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.phase});
  final MicCheckPhase phase;

  @override
  Widget build(BuildContext context) {
    final stage = StageTheme.of(context);
    final current = switch (phase) {
      MicCheckPhase.permission => 0,
      MicCheckPhase.silence => 1,
      MicCheckPhase.getReady ||
      MicCheckPhase.voice ||
      MicCheckPhase.assessing => 2,
      MicCheckPhase.finished => 3,
      _ => -1,
    };
    final labels = [
      tr('İzin', 'Permission'),
      tr('Sessizlik', 'Silence'),
      tr('Ses', 'Voice'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              children: [
                ProgressBar(
                  value: i < current ? 1 : (i == current ? 0.5 : 0),
                  height: 5,
                  color: stage.ink,
                  track: stage.soft,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    labels[i],
                    style: TT.small.copyWith(
                      color: i == current ? TC.ink : TC.muted,
                      fontWeight: i == current ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// What the stage says in a phase: the headline and the line under it.
(String, String) _phaseWords(
  MicCheckPhase phase, {
  required bool unavailable,
}) => unavailable
    ? (
        tr('Bu cihazda başlatılamadı', 'Could not start on this device'),
        tr(
          'Mikrofon testi burada çalışmıyor. İstersen bu adımı geç.',
          'The microphone check does not run here. Skip this step if you like.',
        ),
      )
    : switch (phase) {
        MicCheckPhase.permission => (
          tr('Mikrofon izni', 'Microphone permission'),
          tr(
            'İzin yalnız bu test ve ses egzersizleri için kullanılır.',
            'The permission is used only for this check and voice exercises.',
          ),
        ),
        MicCheckPhase.silence => (
          tr('Birkaç saniye sessiz kal', 'Stay quiet for a few seconds'),
          tr(
            'Ortamın gürültüsünü ölçüyoruz; konuşma ve telefona dokunma.',
            'We are measuring the room noise; do not talk or touch the phone.',
          ),
        ),
        MicCheckPhase.getReady => (
          tr('Hazırlan…', 'Get ready…'),
          tr(
            'Birazdan rahat bir "yaa" söyleyeceksin.',
            'In a moment you will sing an easy "yah".',
          ),
        ),
        MicCheckPhase.voice => (
          tr('Şimdi rahat bir "yaa" söyle', 'Now sing an easy "yah"'),
          tr(
            'Konuşur gibi, zorlamadan ve sabit tut.',
            'Like speaking, without forcing, and hold it steady.',
          ),
        ),
        MicCheckPhase.assessing => (
          tr('Kayıt kontrol ediliyor…', 'Checking the recording…'),
          tr(
            'Ses seviyesi, kırpılma ve ortamdan ayrışma.',
            'Level, clipping and separation from the room.',
          ),
        ),
        _ => (
          tr('Hazır olduğunda başlat', 'Start when you are ready'),
          tr(
            'Mikrofon yalnız sen başlatınca açılır. Sessiz bir yer seç, '
                'telefonu yüzünden 20–30 cm uzakta tut.',
            'The microphone opens only when you start. Pick a quiet place '
                'and hold the phone 20–30 cm from your face.',
          ),
        ),
      };

/// What to do next and the raw values, when there are any.
class _ResultNotes extends StatelessWidget {
  const _ResultNotes({required this.result, required this.tips});
  final MicCheckResult result;
  final List<String> tips;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final tip in tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Ic.chevronRight, size: 16, color: TC.muted),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(tip, style: TT.body)),
              ],
            ),
          ),
        if (result.noiseFloorDb != null) ...[
          const SizedBox(height: 6),
          Text(
            _details(result),
            key: const Key('mic_check_details'),
            style: TT.small,
          ),
          if (_diagnostics(result) case final d?) ...[
            const SizedBox(height: 4),
            Text(d, key: const Key('mic_check_diagnostics'), style: TT.small),
          ],
        ],
      ],
    ),
  );

  static String _db(double v) => v.toStringAsFixed(0).replaceAll('-', '−');

  /// Raw troubleshooting values for a floor that reads unexpectedly loud:
  /// constant offset, loudest sample, floor without the offset, route.
  static String? _diagnostics(MicCheckResult r) {
    final f = r.floor;
    final dc = f?.dcOffset;
    final peak = f?.peakDb;
    final centred = f?.centredFloorDb;
    if (f == null || dc == null || peak == null || centred == null) {
      return null;
    }
    final route = f.stamp.route;
    final dcText = dc.toStringAsFixed(3).replaceAll('-', '−');
    return tr(
      'Tanı: DC $dcText · tepe ${_db(peak)} dBFS · DC\'siz taban '
          '${_db(centred)} dBFS · giriş ${route.input.name} › çıkış '
          '${route.output.name}',
      'Diagnostics: DC $dcText · peak ${_db(peak)} dBFS · floor without DC '
          '${_db(centred)} dBFS · input ${route.input.name} › output '
          '${route.output.name}',
    );
  }

  static String _details(MicCheckResult r) {
    final floor = _db(r.noiseFloorDb!);
    final snr = r.signalToNoiseDb;
    return snr == null
        ? tr(
            'Ortam: $floor dBFS · cihaza göre ayarlanmamış ham değer',
            'Room: $floor dBFS · raw value, not device-calibrated',
          )
        : tr(
            'Ortam: $floor dBFS · ayrışma: ${_db(snr)} dB · cihaza göre '
                'ayarlanmamış ham değer',
            'Room: $floor dBFS · separation: ${_db(snr)} dB · raw value, not '
                'device-calibrated',
          );
  }
}

/// A result's headline and what to do about it.
(String, List<String>) _resultCopy(MicCheckResult r) => switch (r.status) {
  MicCheckStatus.ready => (
    tr('Hazır', 'Ready'),
    [
      tr(
        'Sesin net alınıyor ve ortam yeterince sessiz.',
        'Your voice comes through clearly and the room is quiet enough.',
      ),
      tr(
        'Yer veya kulaklık değişirse testi tekrarla.',
        'Repeat the check if you change place or headphones.',
      ),
    ],
  ),
  MicCheckStatus.noisyRoom => (
    tr('Ortam gürültülü', 'The room is noisy'),
    [
      tr(
        'Daha sessiz bir odaya geç; fan, TV ya da müziği kapat.',
        'Move to a quieter room; turn off fans, TV or music.',
      ),
      tr(
        'Mikrofonlu kulaklık ortam sesini azaltabilir.',
        'A headset with a microphone can reduce room noise.',
      ),
    ],
  ),
  MicCheckStatus.tooQuiet => (
    tr('Ses çok kısık', 'Your voice is too quiet'),
    [
      tr(
        'Telefonu biraz yaklaştır; mikrofon deliğini kapatma.',
        'Bring the phone a little closer; do not cover the microphone.',
      ),
      tr(
        'Biraz daha güçlü ama zorlamadan söyle.',
        'Sing a little stronger, without forcing.',
      ),
    ],
  ),
  MicCheckStatus.tooLoud => (
    tr('Ses çok yüksek · kırpılıyor', 'Too loud · clipping'),
    [
      tr('Telefonu biraz uzaklaştır.', 'Move the phone a little further away.'),
      tr(
        'Bağırmadan, rahat bir sesle söyle.',
        'Sing comfortably, without shouting.',
      ),
    ],
  ),
  MicCheckStatus.permissionDenied => (
    tr('Mikrofon izni yok', 'No microphone permission'),
    [
      tr(
        'İstersen bu adımı geç; ses ölçümü izin verilene kadar yapılmaz.',
        'Skip this step if you like; voice measuring waits for permission.',
      ),
      tr(
        'Ayarlar > Vocalart > Mikrofon\'dan açabilirsin.',
        'You can turn it on in Settings > Vocalart > Microphone.',
      ),
    ],
  ),
  MicCheckStatus.notMeasured => (
    tr('Ölçülemedi', 'Not measured'),
    [
      switch (r.gap) {
        MicCheckGap.activityDuringSilence => tr(
          'Sessiz kalma sırasında ses duyuldu. Tekrar dene ve o birkaç '
              'saniye konuşma.',
          'Sound was heard while you were meant to be quiet. Try again '
              'and stay silent for those seconds.',
        ),
        MicCheckGap.earlyActivity => tr(
          '"Şimdi söyle" yazısını görünce başla.',
          'Start when you see "Now sing".',
        ),
        MicCheckGap.calibrationLost => tr(
          'Ses yolu değişti (ör. kulaklık takıldı). Testi baştan yap.',
          'The audio route changed (e.g. headphones). Start the check again.',
        ),
        MicCheckGap.cleanupFailed => tr(
          'Ses kaynakları kapatılamadı. Ekranı kapatıp yeniden aç.',
          'Audio cleanup failed. Close and reopen this screen.',
        ),
        MicCheckGap.invalidCapture || MicCheckGap.captureFailed || null => tr(
          'Kayıt alınamadı ya da kesildi. Tekrar dene.',
          'Nothing usable was recorded, or it was interrupted. Try again.',
        ),
      },
    ],
  ),
};
