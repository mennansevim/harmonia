import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/lang.dart';
import '../../infrastructure/storage/file_review_pilot_log.dart';
import '../ui/kit.dart';

/// Local device-QA UI. Its caller must supply the same log as the event sink.
class ReviewPilotScreen extends StatefulWidget {
  const ReviewPilotScreen({super.key, required this.log, required this.clock});

  final FileReviewPilotLog log;
  final DateTime Function() clock;

  @override
  State<ReviewPilotScreen> createState() => _ReviewPilotScreenState();
}

class _ReviewPilotScreenState extends State<ReviewPilotScreen> {
  final _code = TextEditingController();
  ReviewPilotStatus? _status;
  bool _busy = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      _message = tr('İşlem tamamlanamadı.', 'The operation did not complete.');
    }
    if (!mounted) return;
    try {
      _status = await widget.log.statusAt(widget.clock());
    } catch (_) {
      _status = null;
      _message = tr(
        'Yerel günlük okunamadı.',
        'The local log could not be read.',
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<bool> _confirm(String title, String content, String confirm) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('Vazgeç', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirm),
            ),
          ],
        ),
      ) ==
      true;

  Future<void> _enroll() async {
    final code = _code.text;
    if (!RegExp(r'^[A-Za-z0-9_-]{1,32}$').hasMatch(code)) {
      setState(
        () => _message = tr(
          'Geçerli bir pilot kodu gir.',
          'Enter a valid pilot code.',
        ),
      );
      return;
    }
    final approved = await _confirm(
      tr('Yerel kayda izin ver?', 'Allow local logging?'),
      tr(
        'İstersen daha sonra izni geri çekip yerel günlüğü silebilirsin.',
        'You can withdraw permission and delete the local log later.',
      ),
      tr('İzin ver', 'Allow'),
    );
    if (!approved || !mounted || _busy) return;
    await _run(() async {
      await widget.log.enroll(
        confirmed: true,
        participantCode: code,
        at: widget.clock(),
      );
      if (mounted) _code.clear();
    });
  }

  Future<void> _export() async {
    final approved = await _confirm(
      tr('JSON kopyasını göster?', 'Show a JSON copy?'),
      tr(
        'Uygulama dosya oluşturmaz veya veri göndermez. Kendin kopyalarsan cihazın panoyu eşzamanlayabilir; izin geri çekilse de o kopya kalabilir.',
        'The app does not create a file or send data. If you copy it yourself, your device may sync the clipboard; withdrawing permission cannot remove that copy.',
      ),
      tr('JSON’u göster', 'Show JSON'),
    );
    if (!approved || !mounted || _busy) return;
    String? json;
    await _run(() async {
      json = await widget.log.exportJson(confirmed: true, at: widget.clock());
    });
    final document = json;
    if (!mounted || document == null || _status == null) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Yerel JSON kopyası', 'Local JSON copy')),
        scrollable: true,
        content: SelectableText(document, key: const Key('review_pilot_json')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('Kapat', 'Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _revoke() async {
    final approved = await _confirm(
      tr(
        'İzni geri çek ve günlüğü sil?',
        'Withdraw permission and delete the log?',
      ),
      tr(
        'Önceden dışa aktarılan kopyalar bu işlemden etkilenmez.',
        'Previously exported copies are not affected.',
      ),
      tr('İzni geri çek', 'Withdraw permission'),
    );
    if (approved && mounted && !_busy) await _run(widget.log.revoke);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    appBar: AppBar(title: Text(tr('Tekrar kartı pilotu', 'Review-card pilot'))),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            tr(
              'İzin verirsen dört hafta boyunca yeni ders sunumları, tekrarların ilk yanıtı, yarı ömür ve kapı denemeleri bu cihazda kaydedilir. Ses, ad ve e-posta kaydedilmez.',
              'If you agree, lesson introductions, first review answers, half-lives and gate attempts are logged here for four weeks. Audio, name and email are not logged.',
            ),
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          if (!_busy) ...[
            Text(switch (_status) {
              ReviewPilotStatus.notEnrolled => tr('Kapalı', 'Off'),
              ReviewPilotStatus.collecting => tr(
                'İzin verildi',
                'Permission granted',
              ),
              ReviewPilotStatus.windowEnded => tr(
                'Dört haftalık süre doldu',
                'The four-week window ended',
              ),
              ReviewPilotStatus.cleanupRequired => tr(
                'Veri toplama durdu. Yerel silmeyi yeniden dene.',
                'Logging is blocked. Retry deleting the local log.',
              ),
              null => tr('Durum bilinmiyor', 'Status unknown'),
            }),
            if (_status == ReviewPilotStatus.notEnrolled) ...[
              TextField(
                key: const Key('review_pilot_code'),
                controller: _code,
                maxLength: 32,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_-]')),
                ],
                decoration: InputDecoration(
                  labelText: tr(
                    'Verilen pilot kodu (ad değil)',
                    'Assigned pilot code (not your name)',
                  ),
                ),
              ),
              FilledButton(
                onPressed: _enroll,
                child: Text(tr('Katıl', 'Join')),
              ),
            ] else ...[
              if (_status == ReviewPilotStatus.collecting ||
                  _status == ReviewPilotStatus.windowEnded)
                OutlinedButton(
                  onPressed: _export,
                  child: Text(tr('JSON dışa aktar', 'Export JSON')),
                ),
              OutlinedButton(
                onPressed: _revoke,
                child: Text(tr('İzni geri çek ve sil', 'Withdraw and delete')),
              ),
            ],
          ],
          if (_message case final message?) Text(message),
        ],
      ),
    ),
  );
}
