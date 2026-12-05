import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../infrastructure/audio/pcm16_wav.dart';
import '../app/scope.dart';
import '../domain/kept_takes.dart';
import '../domain/music.dart';
import '../ui/kit.dart';
import 'exercise_catalog.dart';
import 'melody_echo.dart';

/// "3 Ara 2026" / "3 Dec 2026".
String keptTakeDate(DateTime d) {
  const trMonths = [
    'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
    'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
  ];
  const enMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${d.day} ${tr(trMonths[d.month - 1], enMonths[d.month - 1])} '
      '${d.year}';
}

/// Asks before a take is kept: where it stays, and what it replaces.
class KeepTakeSheet extends StatelessWidget {
  const KeepTakeSheet({super.key, required this.plan, required this.kept});
  final KeepPlan plan;
  final List<KeptTake> kept;

  @override
  Widget build(BuildContext context) {
    final (String title, String? note, String action) = switch (plan) {
      KeepOtherMelody(:final kept) => (
        tr(
          'Önceki kayıtlar başka bir ezgiden',
          'Your kept takes are of another melody',
        ),
        tr(
          'Cihazında “${kept.melodyName}” kayıtların var (${keptTakeDate(kept.recordedAt)}). İki kayıt aynı ezgiden ve aynı tondan olmalı. Bunu saklarsam eski kayıtlar silinir.',
          'You have takes of “${kept.melodyName}” (${keptTakeDate(kept.recordedAt)}). Both takes must be the same melody in the same key. Keeping this one deletes the old takes.',
        ),
        tr('Eskileri sil ve sakla', 'Delete the old ones and keep'),
      ),
      KeepAllowed(:final replaces?) => (
        tr('Bu denemeyi sakla', 'Keep this take'),
        tr(
          'İlk kaydın kalır; bu deneme ${_date(replaces)} tarihli son kaydının yerini alır.',
          'Your first take stays; this one replaces your latest take from ${_date(replaces)}.',
        ),
        tr('Sakla', 'Keep'),
      ),
      KeepAllowed() => (
        tr('Bu denemeyi sakla', 'Keep this take'),
        null,
        tr('Sakla', 'Keep'),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, key: const Key('keep_title'), style: TT.h3),
        const SizedBox(height: 8),
        Text(
          tr(
            'Kayıt yalnız bu cihazda kalır; yüklenmez, paylaşılmaz ve puanlanmaz. Gelişim sekmesindeki “İki kaydı dinle” kartından dinler ya da silersin.',
            'The take stays on this device only; it is not uploaded, shared or scored. Listen to it or delete it from “Hear two takes” in Progress.',
          ),
          style: TT.small,
        ),
        if (note != null) ...[
          const SizedBox(height: 8),
          Text(
            note,
            key: const Key('keep_note'),
            style: TT.small.copyWith(color: TC.ink),
          ),
        ],
        const SizedBox(height: 16),
        BigButton(
          key: const Key('keep_confirm'),
          label: action,
          icon: Ic.check,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        TextLink(
          tr('Vazgeç', 'Cancel'),
          key: const Key('keep_cancel'),
          onTap: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }

  String _date(String id) {
    for (final t in kept) {
      if (t.id == id) return keptTakeDate(t.recordedAt);
    }
    return '';
  }
}

/// Progress card "Hear two takes" (P3): the first kept take and the latest
/// one of the same melody, one after the other, by ear. No figure, no
/// "improvement" claim: the learner judges by listening.
class TwoTakesCard extends StatefulWidget {
  const TwoTakesCard({super.key});
  @override
  State<TwoTakesCard> createState() => _TwoTakesCardState();
}

class _TwoTakesCardState extends State<TwoTakesCard> {
  List<KeptTake>? _takes;
  KeptTakeStore? _store;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = TrainerScope.read(context).keptTakes;
    if (store != _store) {
      _store?.removeListener(_changed);
      _store = store;
      store?.addListener(_changed);
      unawaited(_load());
    }
  }

  void _changed() => unawaited(_load());

  @override
  void dispose() {
    _store?.removeListener(_changed);
    super.dispose();
  }

  Future<void> _load() async {
    final store = _store;
    if (store == null) return;
    List<KeptTake> takes;
    try {
      takes = await store.list();
    } catch (_) {
      takes = const [];
    }
    if (mounted) setState(() => _takes = takes);
  }

  Future<List<double>?> _samples(KeptTake t) async {
    try {
      return await _store!.samples(t.id);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = tr(
            'Bu kayıt artık okunamıyor. Silip yeniden saklayabilirsin.',
            'This take can no longer be read. You can delete it and keep a new one.',
          ),
        );
      }
      return null;
    }
  }

  Future<void> _play(KeptTake t) async {
    final samples = await _samples(t);
    if (samples == null || !mounted) return;
    setState(() => _error = null);
    final audio = TrainerScope.read(context).audio;
    await audio.playRecording(
      Pcm16Wav(sampleRateHz: t.sampleRateHz, samples: samples),
    );
  }

  /// Both takes with a short pause between them, as one sound.
  Future<void> _playBoth(KeptTake a, KeptTake b) async {
    final first = await _samples(a), second = await _samples(b);
    if (first == null || second == null || !mounted) return;
    setState(() => _error = null);
    final audio = TrainerScope.read(context).audio;
    await audio.playRecording(
      Pcm16Wav(
        sampleRateHz: a.sampleRateHz,
        samples: [
          ...first,
          ...List<double>.filled(a.sampleRateHz * 8 ~/ 10, 0),
          ...second,
        ],
      ),
    );
  }

  Future<void> _deleteAll() async {
    final ok = await confirmDialog(
      context,
      title: tr('Kayıtlar silinsin mi?', 'Delete the takes?'),
      message: tr(
        'Cihazındaki iki kayıt da silinir. Bu geri alınamaz.',
        'Both takes on your device are deleted. This cannot be undone.',
      ),
      cancel: tr('Vazgeç', 'Cancel'),
      confirm: tr('Sil', 'Delete'),
    );
    if (!ok || !mounted) return;
    unawaited(TrainerScope.read(context).audio.stop());
    try {
      await _store!.deleteAll();
    } catch (_) {}
    await _load();
  }

  void _singAgain(KeptTake t) {
    unawaited(TrainerScope.read(context).audio.stop());
    pushExercise(context, MelodyEchoScreen(again: t), deviceOnly: true);
  }

  @override
  Widget build(BuildContext context) {
    final takes = _takes;
    // The entry point is "keep this take" on the echo screen; the card
    // appears once there is something to hear.
    if (_store == null || takes == null || takes.isEmpty) {
      return const SizedBox.shrink();
    }
    final first = takes.isEmpty ? null : takes.first;
    final last = takes.length < 2 ? null : takes.last;
    final notation = TrainerScope.of(context).store.notation;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: AppCard(
        key: const Key('two_takes_card'),
        radius: 22,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('İki kaydı dinle', 'Hear two takes'), style: TT.h3),
            const SizedBox(height: 6),
            Text(
              switch ((first, last)) {
                (null, _) => tr(
                  'Ezgi tekrarında bir denemeni cihazında sakla. Bir süre sonra aynı ezgiyi aynı tonda yeniden söyle ve iki kaydı arka arkaya dinle.',
                  'Keep a melody-echo take on your device. Later, sing the same melody in the same key and hear both takes back to back.',
                ),
                (final f?, null) => tr(
                  '“${f.melodyName}” · ${_notes(f, notation)}. İkinci kayıt için aynı ezgiyi yeniden söyle ve sakla.',
                  '“${f.melodyName}” · ${_notes(f, notation)}. Sing the same melody again and keep it for a second take.',
                ),
                (final f?, final l?) =>
                  tr(
                        '“${f.melodyName}” · ${_notes(f, notation)}. Değişimi kendi kulağınla dinle; uygulama bir puan ya da yüzde vermez.',
                        '“${f.melodyName}” · ${_notes(f, notation)}. Judge the change by ear; the app gives no score or percentage.',
                      ) +
                      (f.sameConditions(l)
                          ? ''
                          : tr(
                              ' Koşullar farklı: ezgi sürümü ya da tonu aynı değil.',
                              ' Conditions differ: the melody version or key is not the same.',
                            )),
              },
              key: const Key('two_takes_text'),
              style: TT.small,
            ),
            if (_error case final e?) ...[
              const SizedBox(height: 6),
              Text(e, style: TT.small.copyWith(color: TC.coralDeep)),
            ],
            if (first != null) ...[
              const SizedBox(height: 12),
              SoftButton(
                key: const Key('two_takes_first'),
                label: tr(
                  'İlk kayıt · ${keptTakeDate(first.recordedAt)}',
                  'First take · ${keptTakeDate(first.recordedAt)}',
                ),
                onPressed: () => unawaited(_play(first)),
              ),
            ],
            if (last != null) ...[
              const SizedBox(height: 8),
              SoftButton(
                key: const Key('two_takes_last'),
                label: tr(
                  'Son kayıt · ${keptTakeDate(last.recordedAt)}',
                  'Latest take · ${keptTakeDate(last.recordedAt)}',
                ),
                onPressed: () => unawaited(_play(last)),
              ),
              if (first!.sampleRateHz == last.sampleRateHz) ...[
                const SizedBox(height: 8),
                BigButton(
                  key: const Key('two_takes_both'),
                  label: tr('Arka arkaya dinle', 'Play back to back'),
                  icon: Ic.volume2,
                  onPressed: () => unawaited(_playBoth(first, last)),
                ),
              ],
            ],
            if (first != null) ...[
              TextLink(
                tr('Aynı ezgiyi yeniden söyle', 'Sing the same melody again'),
                key: const Key('two_takes_again'),
                onTap: () => _singAgain(first),
              ),
              TextLink(
                tr('Kayıtları sil', 'Delete the takes'),
                key: const Key('two_takes_delete'),
                onTap: () => unawaited(_deleteAll()),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _notes(KeptTake t, NoteNotation notation) =>
      [for (final n in t.notes) PitchClass.midiName(n, notation)].join(' ');
}
