import 'dart:io';
import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'application/starter_triad_practice.dart';
import 'application/starter_triad_practice_session.dart';
import 'domain/perception/starter_triad_round.dart';
import 'features/chord_exercise/starter_triad_qa_screen.dart';
import 'infrastructure/audio/just_audio_clip_player.dart';
import 'infrastructure/audio/reviewed_chord_bank_loader.dart';

/// Separate debug entry point: never imported by the normal trainer.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const requested = bool.fromEnvironment('STARTER_TRIAD_DEVICE_QA');
  runApp(
    MaterialApp(
      home: kDebugMode && requested
          ? StarterTriadQaLauncher(
              openSession: _openPrivateSession,
              watchInterruptions: _watchPrivateAudio,
            )
          : const Scaffold(body: Center(child: Text('Private QA disabled.'))),
    ),
  );
}

Future<List<Stream<void>>> _watchPrivateAudio() async {
  final audio = await AudioSession.instance;
  return [
    audio.interruptionEventStream
        .where((event) => event.begin)
        .map<void>((_) {}),
    audio.becomingNoisyEventStream,
    audio.devicesChangedEventStream.map<void>((_) {}),
  ];
}

Future<StarterTriadPracticeSession> _openPrivateSession(
  StarterTriadLevel level,
) async {
  final temporary = await getTemporaryDirectory();
  final root = Directory('${temporary.path}/starter-triad-qa');
  final packet = await ReviewedChordBankLoader(
    root: root,
  ).loadStarterTriadsForPrivateQa();
  final practice = StarterTriadPractice.forPrivateQa(
    level: level,
    packet: packet,
    random: Random(),
  );
  return StarterTriadPracticeSession(
    practice: practice,
    player: JustAudioClipPlayer(requireNaturalCompletion: true),
  );
}

class StarterTriadQaLauncher extends StatefulWidget {
  const StarterTriadQaLauncher({
    super.key,
    required this.openSession,
    this.watchInterruptions,
  });

  final Future<StarterTriadPracticeSession> Function(StarterTriadLevel level)
  openSession;
  final Future<List<Stream<void>>> Function()? watchInterruptions;

  @override
  State<StarterTriadQaLauncher> createState() => _StarterTriadQaLauncherState();
}

class _StarterTriadQaLauncherState extends State<StarterTriadQaLauncher> {
  bool _busy = false;
  String? _failure;

  Future<void> _open(StarterTriadLevel level) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    StarterTriadPracticeSession? session;
    try {
      final opened = session = await widget.openSession(level);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => StarterTriadQaScreen(
            session: opened,
            watchInterruptions: widget.watchInterruptions,
          ),
        ),
      );
      await opened.close();
    } on ChordBankLoadException catch (error) {
      // No paths, labels, or private manifest contents in the error surface.
      _failure = 'Packet unavailable: ${error.failure.name}.';
    } catch (_) {
      _failure = 'Private test could not be opened or closed.';
    } finally {
      session?.dispose();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('S8–S9 · Private device QA')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'This debug-only test uses a local, manually supplied K5 packet. '
            'It does not record, upload, or save progress.',
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          for (final level in StarterTriadLevel.values)
            FilledButton(
              onPressed: _busy ? null : () => _open(level),
              child: Text('Open ${level.name.toUpperCase()}'),
            ),
          if (_failure case final failure?)
            Semantics(liveRegion: true, child: Text(failure)),
        ],
      ),
    ),
  );
}
