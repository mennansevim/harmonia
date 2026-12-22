import '../../infrastructure/audio/platform_recording_pitch_worker.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../../infrastructure/audio/plugin_audio_lab_backend.dart';
import 'trainer_pitch_sing_session.dart';

/// Production composition only. Construction does not request permission,
/// start playback or open the microphone; those remain explicit UI actions.
TrainerPitchSingSession createMobileTrainerPitchSingSession(
  TrainerPitchSingTarget target,
) => TrainerPitchSingSession(
  target: target,
  // Live PCM only feeds the display-only pitch hint; the owned WAV and its
  // analysis are unchanged.
  capture: PluginAudioLabBackend(livePcm: true),
  // A stopped or paused reference must not open the answer microphone.
  referencePlayer: JustAudioClipPlayer(requireNaturalCompletion: true),
  worker: platformRecordingPitchWorker(),
);
