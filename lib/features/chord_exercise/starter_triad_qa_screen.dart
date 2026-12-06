import 'package:flutter/material.dart';

import '../../application/starter_triad_practice_session.dart';
import '../../domain/lang.dart';
import '../../domain/perception/starter_triad_round.dart';

/// Standalone private test surface; intentionally absent from product routes.
/// The caller supplies a fresh session and disposes the notifier afterwards.
class StarterTriadQaScreen extends StatefulWidget {
  const StarterTriadQaScreen({super.key, required this.session});

  final StarterTriadPracticeSession session;

  @override
  State<StarterTriadQaScreen> createState() => _StarterTriadQaScreenState();
}

class _StarterTriadQaScreenState extends State<StarterTriadQaScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) widget.session.stop().ignore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
            final status = switch (phase) {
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
                    : tr('Kayıt çalınamadı.', 'Could not play the recording.'),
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
                      onPressed: session.canPlay ? session.play : null,
                      child: Text(tr('Kaydı dinle', 'Play recording')),
                    ),
                  for (final option in level.options)
                    OutlinedButton(
                      onPressed: phase == StarterTriadPhase.canAnswer
                          ? () => session.answer(option)
                          : null,
                      child: Text(_label(option)),
                    ),
                  if (phase == StarterTriadPhase.answered)
                    FilledButton(
                      onPressed: session.next,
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
