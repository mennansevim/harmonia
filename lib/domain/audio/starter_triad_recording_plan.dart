import 'reviewed_chord_recording_manifest.dart';

/// S8–S9 recording intake (K5): the eight major/minor, four diminished
/// and four augmented root-position voicings from the approved plan.
/// This list is planning metadata, not clearance or a playable catalog.
const starterTriadTargets = <String, List<int>>{
  '3-notes/C4-E4-G4.wav': [60, 64, 67],
  '3-notes/F3-A3-C4.wav': [53, 57, 60],
  '3-notes/G3-B3-D4.wav': [55, 59, 62],
  '3-notes/D4-Fs4-A4.wav': [62, 66, 69],
  '3-notes/A3-C4-E4.wav': [57, 60, 64],
  '3-notes/D4-F4-A4.wav': [62, 65, 69],
  '3-notes/E4-G4-B4.wav': [64, 67, 71],
  '3-notes/C4-Eb4-G4.wav': [60, 63, 67],
  '3-notes/B3-D4-F4.wav': [59, 62, 65],
  '3-notes/D4-F4-Ab4.wav': [62, 65, 68],
  '3-notes/C4-E4-Gs4.wav': [60, 64, 68],
  '3-notes/F4-A4-Cs5.wav': [65, 69, 73],
  '3-notes/C4-Eb4-Gb4.wav': [60, 63, 66],
  '3-notes/E4-G4-Bb4.wav': [64, 67, 70],
  '3-notes/G3-B3-Ds4.wav': [55, 59, 63],
  '3-notes/D4-Fs4-As4.wav': [62, 66, 70],
};

bool matchesStarterTriadPlan(ReviewedChordRecordingManifest manifest) =>
    manifest.recordings.length == starterTriadTargets.length &&
    manifest.recordings.every((row) {
      final target = starterTriadTargets[row.relativePath];
      return target != null &&
          row.voiceCount == 3 &&
          row.channels == 1 &&
          row.sampleRateHz == 48000 &&
          Iterable<int>.generate(
            target.length,
          ).every((i) => row.targetMidiNotes[i] == target[i]);
    });
