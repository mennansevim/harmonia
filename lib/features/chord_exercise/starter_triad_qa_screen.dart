import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/starter_triad_practice_session.dart';
import '../../domain/lang.dart';
import '../../domain/perception/starter_triad_round.dart';

/// Standalone private test surface; intentionally absent from product routes.
/// The caller supplies a fresh session and disposes the notifier afterwards.
class StarterTriadQaScreen extends StatefulWidget {
  const StarterTriadQaScreen({
    super.key,
    required this.session,
    this.watchInterruptions,
  });

  final StarterTriadPracticeSession session;
  final Future<List<Stream<void>>> Function()? watchInterruptions;

  @override
  State<StarterTriadQaScreen> createState() => _StarterTriadQaScreenState();
}

class _StarterTriadQaScreenState extends State<StarterTriadQaScreen>
    with WidgetsBindingObserver {
  final _subscriptions = <StreamSubscription<void>>[];
  bool _monitoringReady = false;
  bool _monitoringFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final watch = widget.watchInterruptions;
    if (watch == null) {
      _monitoringReady = true;
    } else {
      unawaited(_watch(watch));
    }
  }

  Future<void> _watch(Future<List<Stream<void>>> Function() watch) async {
    try {
      final streams = await watch();
      if (!mounted) return;
      if (streams.isEmpty) throw StateError('No interruption monitor');
      for (final stream in streams) {
        _subscriptions.add(
          stream.listen(
            (_) => widget.session.stop().ignore(),
            onError: (Object _, StackTrace _) => _disableMonitoring(),
            onDone: _disableMonitoring,
          ),
        );
      }
      if (!_monitoringFailed) setState(() => _monitoringReady = true);
    } catch (_) {
      _disableMonitoring();
    }
  }

  void _disableMonitoring() {
    if (!mounted || _monitoringFailed) return;
    setState(() {
      _monitoringFailed = true;
      _monitoringReady = false;
    });
    widget.session.stop().ignore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) widget.session.stop().ignore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _subscriptions) {
      subscription.cancel().ignore();
    }
    widget.session.close().ignore();
    super.dispose();
  }

  String _label(StarterTriadQuality quality) => switch (quality) {
    StarterTriadQuality.major => tr('Majör', 'Major'),
    StarterTriadQuality.minor => tr('Minör', 'Minor'),
    StarterTriadQuality.diminished => tr('Eksik', 'Diminished'),
    StarterTriadQuality.augmented => tr('Artık', 'Augmented'),
  };

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final level = session.practice.round.level;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Akor · Özel test', 'Chord · Private QA'))),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: session,
          builder: (context, _) {
            final phase = session.phase;
            final score = session.score;
            final status = !_monitoringReady
                ? _monitoringFailed
                      ? tr(
                          'Ses kesintileri izlenemiyor.',
                          'Audio interruptions cannot be monitored.',
                        )
                      : tr(
                          'Ses kesintisi izleyicisi hazırlanıyor.',
                          'Preparing the audio interruption monitor.',
                        )
                : switch (phase) {
                    StarterTriadPhase.waiting => tr(
                      'Dinlemeyi başlat.',
                      'Start listening.',
                    ),
                    StarterTriadPhase.playing => tr(
                      'Kayıt çalıyor.',
                      'Playing the recording.',
                    ),
                    StarterTriadPhase.canAnswer => tr(
                      'Akor türünü seç.',
                      'Choose the chord quality.',
                    ),
                    StarterTriadPhase.answered => tr(
                      'Yanıt alındı.',
                      'Answer recorded.',
                    ),
                    StarterTriadPhase.complete => tr(
                      'Test turu tamamlandı.',
                      'Test round complete.',
                    ),
                    StarterTriadPhase.stopping => tr(
                      'Ses durduruluyor.',
                      'Stopping audio.',
                    ),
                    StarterTriadPhase.failed =>
                      session.needsCleanup
                          ? tr(
                              'Ses durdurulamadı. Yeniden dene.',
                              'Could not stop audio. Retry cleanup.',
                            )
                          : tr(
                              'Kayıt çalınamadı.',
                              'Could not play the recording.',
                            ),
                    StarterTriadPhase.closed => tr(
                      'Test oturumu kapalı.',
                      'Test session closed.',
                    ),
                  };
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  '${level.name.toUpperCase()} · ${session.index + 1}/${level.questionCount}',
                ),
                Semantics(liveRegion: true, child: Text(status)),
                const SizedBox(height: 16),
                if (score != null)
                  Text(
                    tr(
                      'Doğru: ${score.correct}/${score.total}',
                      'Correct: ${score.correct}/${score.total}',
                    ),
                  )
                else ...[
                  if (session.needsCleanup)
                    OutlinedButton(
                      onPressed: phase != StarterTriadPhase.stopping
                          ? session.stop
                          : null,
                      child: Text(
                        tr('Durdurmayı yeniden dene', 'Retry stopping audio'),
                      ),
                    )
                  else if (phase != StarterTriadPhase.answered &&
                      phase != StarterTriadPhase.closed)
                    FilledButton(
                      onPressed: _monitoringReady && session.canPlay
                          ? session.play
                          : null,
                      child: Text(tr('Kaydı dinle', 'Play recording')),
                    ),
                  for (final option in level.options)
                    OutlinedButton(
                      onPressed:
                          _monitoringReady &&
                              phase == StarterTriadPhase.canAnswer
                          ? () => session.answer(option)
                          : null,
                      child: Text(_label(option)),
                    ),
                  if (phase == StarterTriadPhase.answered)
                    FilledButton(
                      onPressed: _monitoringReady ? session.next : null,
                      child: Text(tr('İlerle', 'Continue')),
                    ),
                ],
                Text(tr('İlerleme kaydedilmez.', 'Progress is not saved.')),
              ],
            );
          },
        ),
      ),
    );
  }
}
