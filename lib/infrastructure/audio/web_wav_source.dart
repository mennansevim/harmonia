import 'package:just_audio/just_audio.dart';

/// The browser build has no temporary directory: a rendered WAV is played
/// from memory as a `data:` URI. Mobile keeps its owned temp files.
AudioSource wavBytesSource(List<int> wavBytes) =>
    AudioSource.uri(Uri.dataFromBytes(wavBytes, mimeType: 'audio/wav'));
