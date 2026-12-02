/// Standalone visual study: flutter run -t lib/clap_gallery.dart
/// Uses the same ten hand painters as the rhythm exercise; no microphone,
/// audio playback, measurement or score is created by this preview.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import 'trainer/koro/clap_stage.dart';
import 'trainer/ui/kit.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: trainerTheme(),
    home: const ClapGallery(),
  ),
);

class ClapGallery extends StatefulWidget {
  const ClapGallery({super.key});

  @override
  State<ClapGallery> createState() => _ClapGalleryState();
}

class _ClapGalleryState extends State<ClapGallery> with WidgetsBindingObserver {
  final _cue = ClapCue();
  Timer? _timer;
  bool _playing = false;
  double _bpm = 100;
  int _beat = -1;
  ClapStyle _selected = ClapStyle.fallback;
  // Quarter, quarter, two eighths, quarter; all styles share this clock.
  static const _gaps = [1.0, 1.0, 0.5, 0.5, 1.0];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _strike() {
    setState(() => _beat = (_beat + 1) % _gaps.length);
    _cue.strike();
    if (_playing) {
      final delay = Duration(
        microseconds: (60000000 / _bpm * _gaps[_beat]).round(),
      );
      _cue.expect(delay);
      _timer = Timer(delay, _strike);
    }
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _playing = false);
  }

  void _toggle() {
    if (_playing) {
      _stop();
    } else {
      _beat = -1;
      _playing = true;
      _strike();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _cue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Bir ritim, on alkış.', style: TT.h1),
                const SizedBox(height: 8),
                Text(
                  'Hareketleri karşılaştır. Kendine yakın olanı seç.',
                  style: TT.body,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: TC.deckTints[0],
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      Text(_selected.title, style: TT.h2),
                      SizedBox(
                        height: 200,
                        child: Center(
                          child: ClipRect(
                            child: ClapStage(cue: _cue, style: _selected),
                          ),
                        ),
                      ),
                      Text(
                        _selected.blurb,
                        style: TT.body,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: _toggle,
                            icon: Icon(
                              _playing ? Icons.pause : Icons.play_arrow,
                            ),
                            label: Text(_playing ? 'Durdur' : 'Ritmi oynat'),
                          ),
                          SizedBox(
                            width: 210,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _stop();
                                _strike();
                              },
                              icon: const Icon(Icons.touch_app_outlined),
                              label: const Text('Bir kez alkışla'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('${_bpm.round()} BPM', style: TT.h3),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Slider(
                          value: _bpm,
                          min: 60,
                          max: 160,
                          divisions: 20,
                          label: '${_bpm.round()} BPM',
                          semanticFormatterCallback: (v) => '${v.round()} BPM',
                          onChanged: (value) {
                            _stop();
                            setState(() => _bpm = value);
                          },
                        ),
                      ),
                      Text('Sessiz hareket önizlemesi', style: TT.small),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 900
                        ? 5
                        : constraints.maxWidth >= 600
                        ? 3
                        : constraints.maxWidth >= 340
                        ? 2
                        : 1;
                    final width =
                        (constraints.maxWidth - (columns - 1) * 12) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final style in ClapStyle.values)
                          SizedBox(
                            width: width,
                            child: Semantics(
                              selected: style == _selected,
                              child: Material(
                                color: TC.card,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: style == _selected
                                        ? TC.primary
                                        : TC.line,
                                    width: style == _selected ? 2 : 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _selected = style),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: 120,
                                          width: double.infinity,
                                          child: FittedBox(
                                            child: ClapStage(
                                              cue: _cue,
                                              style: style,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          style.title,
                                          style: TT.h3,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
