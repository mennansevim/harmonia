import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';

/// Shown instead of onboarding when the saved progress exists but could not
/// be read (AUDIT-01). Nothing is written while it is up: the learner tries
/// again, or starts over with the unreadable file moved aside.
class StoreRecoveryScreen extends StatefulWidget {
  const StoreRecoveryScreen({super.key, required this.store, this.onLoaded});

  final TrainerStore store;

  /// Called after a retry that read the document.
  final VoidCallback? onLoaded;

  @override
  State<StoreRecoveryScreen> createState() => _StoreRecoveryScreenState();
}

class _StoreRecoveryScreenState extends State<StoreRecoveryScreen> {
  bool _busy = false;
  String? _note;

  Future<void> _retry() async {
    setState(() {
      _busy = true;
      _note = null;
    });
    await widget.store.load();
    if (!widget.store.loadFailed) {
      widget.onLoaded?.call();
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = tr(
        'Hâlâ okunamıyor. Cihazı yeniden başlatıp tekrar deneyebilirsin.',
        'Still unreadable. You can restart the device and try again.',
      );
    });
  }

  Future<void> _startFresh() async {
    final sure = await confirmDialog(
      context,
      title: tr('Sıfırdan başlansın mı?', 'Start over?'),
      message: tr(
        'İlerlemen boş başlar. Okunamayan dosya silinmez; cihazında bir '
            'kenara alınır.',
        'Your progress starts empty. The unreadable file is not deleted; '
            'it is set aside on this device.',
      ),
      cancel: tr('Vazgeç', 'Cancel'),
      confirm: tr('Sıfırdan başla', 'Start over'),
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.store.startFresh();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _note = tr(
          'Dosya taşınamadı; hiçbir şey değişmedi.',
          'The file could not be moved; nothing changed.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    key: const Key('store_recovery'),
    backgroundColor: TC.canvas,
    body: SafeArea(
      child: FitOrScroll(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Center(
                child: TrainerBadge(
                  color: TC.primary,
                  icon: Ic.music2,
                  size: 72,
                ),
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  tr(
                    'Kayıtlı ilerlemen okunamadı',
                    'Your saved progress could not be read',
                  ),
                  textAlign: TextAlign.center,
                  style: TT.h2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  'Dosyaya dokunmadık ve üzerine yazmıyoruz. Önce yeniden '
                      'dene; çoğu zaman geçici bir sorundur.',
                  'We have not touched the file and will not write over it. '
                      'Try again first; this is usually temporary.',
                ),
                textAlign: TextAlign.center,
                style: TT.body,
              ),
              if (_note != null) ...[
                const SizedBox(height: 14),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _note!,
                    key: const Key('store_recovery_note'),
                    textAlign: TextAlign.center,
                    style: TT.small.copyWith(color: TC.ink),
                  ),
                ),
              ],
              const Spacer(),
              BigButton(
                key: const Key('store_recovery_retry'),
                label: tr('Yeniden dene', 'Try again'),
                busy: _busy,
                onPressed: _busy ? null : _retry,
              ),
              const SizedBox(height: 4),
              Center(
                child: TextLink(
                  tr('Sıfırdan başla', 'Start over'),
                  key: const Key('store_recovery_fresh'),
                  onTap: _busy ? () {} : _startFresh,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
