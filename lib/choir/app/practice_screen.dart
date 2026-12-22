import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../audio/take_engine.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../domain/part_ladder.dart';
import '../midi/part_renderer.dart';
import '../online/online_section.dart';
import 'choir_refresh.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'piece_audio.dart';
import 'works_text.dart';

const _bars = ChoirWave.barCount;

/// Own part forward, the rest behind, at any tempo: the MIDI work a singer
/// does before recording. Also serves as the player for a second device.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.piece,
    required this.part,
    this.assignmentId,
    this.crumb = '',
    this.subtitle,
    this.onReady,
  });
  final AssignmentPiece piece;
  final ChoirPart? part;

  /// The assignment this piece is practised for; with it the furthest
  /// ladder step is remembered and "ready" can be marked.
  final String? assignmentId;
  final String crumb;

  /// Instead of the piece's scoring, wording and measures.
  final String? subtitle;

  /// Moves on to recording; null once the piece is sent.
  final VoidCallback? onReady;
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with WidgetsBindingObserver, ChoirRefreshHold {
  late final ChoirPlayer _player;
  late ChoirPart? _own = widget.part;
  var _ownGain = PartStep.listen.ownGain;
  var _othersGain = PartStep.listen.othersGain;
  var _metronome = false;
  var _tempo = 100;
  var _loop = false;
  var _countIn = true;

  /// The first and last measure of the passage, once the file was read.
  (int, int)? _measures;

  /// Where the hard spot starts; null while the whole passage plays.
  int? _spotStart;
  var _spotLength = 2;

  (int, int)? get _spot => switch (_spotStart) {
    null => null,
    final start => (start, start + _spotLength - 1),
  };

  var _busy = false;
  var _playing = false;
  var _stale = true;
  Directory? _dir;
  String? _error;
  List<double> _peaks = const [];
  Duration _position = Duration.zero;
  Duration _length = Duration.zero;
  final _subs = <StreamSubscription<Object?>>[];
  var _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _player = ChoirScope.read(context).newPlayer();
    _readBars();
    _subs
      ..add(
        _player.positions.listen((p) {
          if (mounted) setState(() => _position = p);
        }),
      )
      ..add(
        _player.playingChanges.listen((p) {
          if (mounted) setState(() => _playing = p);
        }),
      );
  }

  /// Quietly: without the measures only the hard spot is not offered. Tried
  /// again once the passage was rendered.
  Future<void> _readBars() async {
    if (_measures != null || widget.piece.midiReferenceId == null) return;
    try {
      final bars = await barsOfPiece(
        ChoirScope.read(context).store,
        widget.piece,
      );
      if (mounted) setState(() => _measures = bars);
    } catch (_) {}
  }

  void _setSpot({bool? on, int? start, int? length}) => _changed(() {
    final (first, last) = _measures!;
    if (on == false) {
      _spotStart = null;
      _loop = false;
      return;
    }
    if (on ?? false) _loop = true;
    final room = last - first + 1;
    _spotLength = (length ?? _spotLength).clamp(2, room < 4 ? room : 4);
    _spotStart = (start ?? _spotStart ?? first).clamp(
      first,
      last - _spotLength + 1,
    );
  });

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _playing) _player.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _subs) {
      s.cancel();
    }
    _player.close();
    _dir?.delete(recursive: true).catchError((Object _) => Directory(''));
    super.dispose();
  }

  void _changed(VoidCallback change) {
    if (_playing) _player.pause();
    // A mix still being made is for the old settings: let it go.
    _generation++;
    setState(() {
      change();
      _stale = true;
      _busy = false;
    });
  }

  Future<void> _toggle() async {
    if (_busy) return;
    if (_playing) {
      await _player.pause();
      return;
    }
    if (!_stale) {
      await _player.play();
      return;
    }
    final scope = ChoirScope.read(context);
    final text = CT.of(context);
    final generation = ++_generation;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final part = await renderPiece(
        store: scope.store,
        piece: widget.piece,
        bars: _spot,
        mix: PartMix(
          ownPart: _own,
          ownGain: _ownGain,
          othersGain: _othersGain,
          metronomeGain: _metronome ? 0.8 : 0,
          tempoFactor: _tempo / 100,
          countInBars: _countIn ? 1 : 0,
        ),
      );
      final bytes = await encodeRendered(part);
      final peaks = await peaksOfPart(part, _bars);
      if (!mounted || generation != _generation) return;
      final dir = _dir ??= await (await scope.workDirectory()).createTemp(
        'choir-practice-',
      );
      final file = File('${dir.path}/mix-$generation.wav');
      await file.writeAsBytes(bytes, flush: true);
      final length = await _player.open(file.path, loop: _loop);
      if (!mounted || generation != _generation) return;
      setState(() {
        _length = length ?? part.duration;
        _peaks = peaks;
        _stale = false;
        _busy = false;
      });
      // Practising a ladder step of my own part leaves a trace on this
      // device; a hand-made mix, another part or a few bars of it do not.
      final step = _step;
      final assignmentId = widget.assignmentId;
      if (step != null &&
          assignmentId != null &&
          _own == widget.part &&
          _spot == null) {
        await scope.store.reachStep(assignmentId, widget.piece.id, step);
      }
      await _player.play();
      await _readBars();
    } on RenderTooLong {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = text.tooLong;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = text.renderFailed;
        });
      }
    }
  }

  void _restart() {
    _player.seek(Duration.zero);
  }

  PartStep? get _step =>
      _own == null ? null : PartStep.matching(_ownGain, _othersGain, _tempo);

  void _useStep(PartStep s) => _changed(() {
    _ownGain = s.ownGain;
    _othersGain = s.othersGain;
    _tempo = s.tempo;
  });

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final piece = widget.piece;
    final ms = _length.inMilliseconds;
    final progress = ms == 0 ? 0.0 : _position.inMilliseconds / ms;
    final own = _own;
    return ChoirPage(
      title: piece.title,
      crumb: widget.crumb,
      subtitle:
          widget.subtitle ??
          '${piece.voicing} · ${text.modeName(piece.mode)} · '
              '${text.sectionText(piece)}',
      bottom: widget.onReady == null
          ? null
          : BigButton(
              key: const Key('practice_ready'),
              label: text.goToSetup,
              icon: Ic.mic,
              onPressed: () {
                _player.pause();
                widget.onReady!();
              },
            ),
      children: [
        Text(text.caps(text.partLabel), style: TT.caps),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            OptionChip(
              key: const Key('practice_full'),
              label: text.fullChoir,
              selected: own == null,
              onTap: () => _changed(() => _own = null),
            ),
            for (final p in ChoirPart.values)
              OptionChip(
                key: Key('practice_part_${p.name}'),
                label: text.partName(p),
                selected: own == p,
                onTap: () => _changed(() => _own = p),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _Steps(step: _step, enabled: own != null, onStep: _useStep),
        if (widget.assignmentId != null && widget.part != null) ...[
          const SizedBox(height: 12),
          _Ready(assignmentId: widget.assignmentId!, piece: piece),
        ],
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Column(
            children: [
              if (own != null)
                _Level(
                  label: text.ownVolume,
                  value: _ownGain,
                  onChanged: (v) => _changed(() => _ownGain = v),
                ),
              _Level(
                label: text.othersVolume,
                value: _othersGain,
                onChanged: (v) => _changed(() => _othersGain = v),
              ),
              _Level(
                key: const Key('practice_tempo'),
                label: text.tempoCaption,
                value: (_tempo - 50) / 70,
                shown: '%$_tempo',
                divisions: 14,
                onChanged: (v) =>
                    _changed(() => _tempo = 50 + (v * 14).round() * 5),
              ),
              _Switch(
                label: text.metronome,
                value: _metronome,
                onChanged: (v) => _changed(() => _metronome = v),
              ),
              _Switch(
                label: text.countIn,
                value: _countIn,
                onChanged: (v) => _changed(() => _countIn = v),
              ),
            ],
          ),
        ),
        if (_measures case (
          final first,
          final last,
        ) when last - first >= 1) ...[
          const SizedBox(height: 12),
          _HardSpot(
            first: first,
            last: last,
            spot: _spot,
            length: _spotLength,
            countIn: _countIn,
            onSwitch: (on) => _setSpot(on: on),
            onStart: (bar) => _setSpot(start: bar),
            onLength: (n) => _setSpot(length: n),
          ),
        ],
        const SizedBox(height: 12),
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoirWave(
                peaks: _peaks.isEmpty ? List.filled(_bars, 0.08) : _peaks,
                progress: progress,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  // Shrinks where a narrow phone leaves less than the clock.
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          clockText(_position),
                          style: TextStyle(color: TC.onHero, fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('practice_restart'),
                    tooltip: text.replayStart,
                    onPressed: ms == 0 ? null : _restart,
                    color: TC.onHero,
                    disabledColor: TC.muted,
                    icon: const Icon(Ic.skipBack),
                  ),
                  const SizedBox(width: 10),
                  LimePlay(
                    key: const Key('practice_play'),
                    playing: _playing,
                    busy: _busy,
                    label: _playing ? text.pause : text.play,
                    onTap: _toggle,
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    key: const Key('practice_loop'),
                    tooltip: text.loop,
                    isSelected: _loop,
                    onPressed: () => _changed(() => _loop = !_loop),
                    color: TC.onHero,
                    selectedIcon: Icon(Ic.repeat, color: TC.sunInk),
                    icon: const Icon(Ic.repeat),
                  ),
                  const Spacer(),
                ],
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: TT.body),
          ),
        const SizedBox(height: 10),
        Text(text.synthNotice, style: TT.small),
      ],
    );
  }
}

/// The fading-support ladder ([PartStep]) over the mix controls. Moving a
/// slider by hand leaves the ladder ("your own mix") without losing it.
class _Steps extends StatelessWidget {
  const _Steps({
    required this.step,
    required this.enabled,
    required this.onStep,
  });
  final PartStep? step;
  final bool enabled;
  final ValueChanged<PartStep> onStep;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final s = step;
    return AppCard(
      key: const Key('practice_steps'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text.caps(text.stepsTitle), style: TT.caps),
          const SizedBox(height: 6),
          Text(enabled ? text.stepsBody : text.chooseOwnPart, style: TT.small),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final p in PartStep.values)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: p == s,
                    label: '${text.stepCount(p)}: ${text.stepName(p)}',
                    child: GestureDetector(
                      key: Key('practice_step_${p.name}'),
                      onTap: enabled ? () => onStep(p) : null,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: 8,
                        decoration: BoxDecoration(
                          color: !enabled
                              ? TC.line
                              : s != null && p.index <= s.index
                              ? TC.primary
                              : TC.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (enabled) ...[
            const SizedBox(height: 10),
            Text(
              s == null
                  ? text.ownMix
                  : '${text.stepCount(s)} · ${text.stepName(s)}',
              style: TT.title,
            ),
            if (s != null) ...[
              const SizedBox(height: 4),
              Text(text.stepHow(s), style: TT.body),
            ],
            if (s?.next != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('practice_next_step'),
                  onPressed: () => onStep(s!.next!),
                  child: Text(text.nextStep),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Two to four bars on repeat: where the singer slips, not the passage.
class _HardSpot extends StatelessWidget {
  const _HardSpot({
    required this.first,
    required this.last,
    required this.spot,
    required this.length,
    required this.countIn,
    required this.onSwitch,
    required this.onStart,
    required this.onLength,
  });
  final int first;
  final int last;
  final (int, int)? spot;
  final int length;
  final bool countIn;
  final ValueChanged<bool> onSwitch;
  final ValueChanged<int> onStart;
  final ValueChanged<int> onLength;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final s = spot;
    final latest = last - length + 1;
    return AppCard(
      key: const Key('practice_spot'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(text.hardSpot, style: TT.title)),
              Switch(
                key: const Key('practice_spot_switch'),
                value: s != null,
                onChanged: onSwitch,
              ),
            ],
          ),
          if (s == null)
            Text(text.hardSpotBody, style: TT.small)
          else ...[
            Text(
              text.hardSpotRange(s.$1, s.$2),
              key: const Key('practice_spot_range'),
              style: TT.h3,
            ),
            if (latest > first)
              Row(
                children: [
                  IconButton(
                    key: const Key('practice_spot_earlier'),
                    tooltip: text.earlier,
                    onPressed: s.$1 > first ? () => onStart(s.$1 - 1) : null,
                    icon: const Icon(Ic.minus),
                  ),
                  Expanded(
                    child: Slider(
                      key: const Key('practice_spot_start'),
                      min: first.toDouble(),
                      max: latest.toDouble(),
                      divisions: latest - first,
                      value: s.$1.toDouble(),
                      semanticFormatterCallback: (v) =>
                          '${text.startBar} ${v.round()}',
                      onChanged: (v) {
                        if (v.round() != s.$1) onStart(v.round());
                      },
                    ),
                  ),
                  IconButton(
                    key: const Key('practice_spot_later'),
                    tooltip: text.later,
                    onPressed: s.$1 < latest ? () => onStart(s.$1 + 1) : null,
                    icon: const Icon(Ic.plus),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (var n = 2; n <= 4 && n <= last - first + 1; n++)
                  OptionChip(
                    key: Key('practice_spot_$n'),
                    label: text.barsLong(n),
                    selected: length == n,
                    onTap: () => onLength(n),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              [
                if (countIn) text.hardSpotCountIn,
                text.hardSpotNoStep,
              ].join(' '),
              style: TT.small,
            ),
          ],
        ],
      ),
    );
  }
}

/// "I can hold my part alone": the singer's own word, offered once they
/// practised the last ladder step. Not a measurement; the choir sees it.
class _Ready extends StatefulWidget {
  const _Ready({required this.assignmentId, required this.piece});
  final String assignmentId;
  final AssignmentPiece piece;
  @override
  State<_Ready> createState() => _ReadyState();
}

class _ReadyState extends State<_Ready> {
  var _busy = false;

  Future<void> _set(bool ready) async {
    final store = ChoirScope.read(context).store;
    final assignment = store.assignments
        .where((a) => a.id == widget.assignmentId)
        .firstOrNull;
    if (assignment == null || _busy) return;
    setState(() => _busy = true);
    await runOnline(
      context,
      () => store.setReady(assignment, widget.piece.id, ready: ready),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final reached = store.ladderStep(widget.assignmentId, widget.piece.id);
    final ready = store.isReady(widget.assignmentId, widget.piece.id);
    final can = ready || reached == PartStep.alone;
    return AppCard(
      key: const Key('practice_ready_card'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(text.readyTitle, style: TT.title)),
              Switch(
                key: const Key('practice_ready_switch'),
                value: ready,
                onChanged: can && !_busy ? _set : null,
              ),
            ],
          ),
          if (reached != null) ...[
            Text(
              text.stepReached(reached),
              key: const Key('practice_reached'),
              style: TT.small,
            ),
            const SizedBox(height: 4),
          ],
          Text(can ? text.readyBody : text.readyNeedsLastStep, style: TT.small),
        ],
      ),
    );
  }
}

class _Level extends StatelessWidget {
  const _Level({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.shown,
    this.divisions,
  });
  final String label;
  final double value;
  final String? shown;
  final int? divisions;
  final ValueChanged<double> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(label, style: TT.body.copyWith(color: TC.ink)),
          ),
          Text(
            shown ?? '%${(value * 100).round()}',
            style: TextStyle(
              color: TC.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
      Slider(
        value: value,
        divisions: divisions,
        padding: const EdgeInsets.symmetric(vertical: 8),
        onChanged: onChanged,
      ),
    ],
  );
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: TT.body.copyWith(color: TC.ink)),
      ),
      Switch(value: value, onChanged: onChanged),
    ],
  );
}
