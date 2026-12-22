import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../trainer/ui/kit.dart';
import '../audio/plugin_take_engine.dart';
import '../audio/take_engine.dart';
import '../data/choir_bundle.dart';
import '../data/choir_store.dart';
import '../domain/choir.dart';
import 'choir_text.dart';

class PickedFile {
  const PickedFile(this.path, this.name);
  final String path;
  final String name;
}

/// The OS file dialogs, behind a seam so screens stay testable.
abstract interface class ChoirFiles {
  Future<PickedFile?> pick();

  /// Opens the share sheet. False when the person dismissed it.
  Future<bool> share(String path, {Rect? origin});
  Future<bool> open(String path);
}

class PluginChoirFiles implements ChoirFiles {
  @override
  Future<PickedFile?> pick() async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return null;
    final file = files.first;
    final path = file.path;
    return path == null ? null : PickedFile(path, file.name);
  }

  @override
  Future<bool> share(String path, {Rect? origin}) async {
    final result = await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], sharePositionOrigin: origin),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  @override
  Future<bool> open(String path) async =>
      (await OpenFilex.open(path)).type == ResultType.done;
}

/// Choir services above the navigator. Absent in tests of unrelated screens;
/// use [maybeOf] from outside the module.
class ChoirScope extends InheritedNotifier<ChoirStore> {
  const ChoirScope({
    super.key,
    required ChoirStore store,
    required this.bundles,
    required this.files,
    required this.newPlayer,
    required this.newCapture,
    required this.workDirectory,
    required super.child,
  }) : super(notifier: store);

  final ChoirBundles bundles;
  final ChoirFiles files;
  final ChoirPlayer Function() newPlayer;
  final TakeCapture Function() newCapture;
  final Future<Directory> Function() workDirectory;

  ChoirStore get store => notifier!;

  factory ChoirScope.live({
    Key? key,
    required ChoirStore store,
    required Widget child,
  }) => ChoirScope(
    key: key,
    store: store,
    bundles: ChoirBundles(store, getTemporaryDirectory),
    files: PluginChoirFiles(),
    newPlayer: PluginChoirPlayer.new,
    newCapture: PluginTakeCapture.new,
    workDirectory: getTemporaryDirectory,
    child: child,
  );

  static ChoirScope of(BuildContext context) => maybeOf(context)!;

  static ChoirScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChoirScope>();

  static ChoirScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ChoirScope>()!;
}

// Small pieces shared by the choir screens.

/// Marks a choir screen shown as a tab of the choir mode's bottom bar
/// rather than pushed: it has no back arrow, and actions that would close
/// the page (leaving or deleting a choir) leave it in place instead.
class ChoirTabFrame extends InheritedWidget {
  const ChoirTabFrame({super.key, this.onPickChoir, required super.child});

  /// Opens the choir picker; the choir's name on its home page calls it.
  final VoidCallback? onPickChoir;

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ChoirTabFrame>() != null;

  static VoidCallback? pickerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChoirTabFrame>()?.onPickChoir;

  @override
  bool updateShouldNotify(ChoirTabFrame oldWidget) =>
      onPickChoir != oldWidget.onPickChoir;
}

/// A pushed choir screen: a back arrow with where you are, a large title,
/// the content, and one action held at the bottom.
class ChoirPage extends StatelessWidget {
  const ChoirPage({
    super.key,
    required this.title,
    required this.children,
    this.crumb = '',
    this.bottom,
    this.trailing,
    this.subtitle,
    this.header,
  });
  final String title;

  /// Stands in for the plain title (the choir's name with its picker).
  final Widget? header;
  final String crumb;
  final List<Widget> children;
  final Widget? bottom;

  /// Sits beside the page's subtitle (a status tag).
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            if (ChoirTabFrame.of(context))
              Padding(
                padding: EdgeInsets.fromLTRB(24, crumb.isEmpty ? 0 : 16, 16, 0),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: crumb.isEmpty
                      ? const SizedBox.shrink()
                      : Text(text.caps(crumb), style: TT.crumb),
                ),
              )
            else
              CrumbBar(
                crumb: text.caps(crumb),
                backLabel: MaterialLocalizations.of(context).backButtonTooltip,
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                children: [
                  header ??
                      Semantics(header: true, child: Text(title, style: TT.h1)),
                  if (subtitle != null || trailing != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 26),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              subtitle ?? '',
                              style: TT.body.copyWith(color: TC.muted),
                            ),
                          ),
                          if (trailing != null)
                            Flexible(
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: trailing,
                              ),
                            ),
                        ],
                      ),
                    ),
                  SizedBox(
                    height:
                        header != null || subtitle != null || trailing != null
                        ? 20
                        : 26,
                  ),
                  ...children,
                ],
              ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}

/// How long is left, in a lime tile.
class DueShape extends StatelessWidget {
  const DueShape({super.key, required this.now, required this.due});
  final DateTime now;
  final DateTime due;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final count = text.dueCount(now, due);
    final fill = now.isAfter(due) ? TC.primarySoft : TC.sun;
    final ink = TC.contrastOn(fill);
    return Semantics(
      label: text.dueLabel(now, due),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 66, minHeight: 66),
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (count != null) ...[
              Text(
                count.$1,
                style: TextStyle(
                  color: ink,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              Text(
                count.$2,
                style: TextStyle(
                  color: ink,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 62),
                child: Text(
                  text.dueLabel(now, due),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bars drawn from real audio: a take's or a render's loudness, or the live
/// microphone level. Height means loudness only, never quality.
class ChoirWave extends StatelessWidget {
  const ChoirWave({
    super.key,
    required this.peaks,
    this.progress = 0,
    this._played,
    this.rest = const Color(0xFF4A4D66),
    this.height = 84,
    this.onSeek,
    this.marks = const [],
  });

  /// Bars across a phone-width card in the design.
  static const barCount = 46;

  final List<double> peaks;
  final double progress;
  final Color? _played;
  Color get played => _played ?? TC.sun;
  final Color rest;
  final double height;
  final ValueChanged<double>? onSeek;

  /// Moments the conductor noted, as fractions of the take.
  final List<double> marks;

  @override
  Widget build(BuildContext context) {
    final seek = onSeek;
    final bars = ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Row(
              children: [
                for (final (i, p) in peaks.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.5),
                      child: Center(
                        child: Container(
                          height: 10 + p * (height - 16),
                          decoration: BoxDecoration(
                            color: (i + 0.5) / peaks.length <= progress
                                ? played
                                : rest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (final m in marks)
              Align(
                alignment: Alignment(m.clamp(0, 1) * 2 - 1, -1),
                child: SizedBox(
                  width: 10,
                  height: height,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(width: 2, height: height, color: TC.onHero),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: played,
                          shape: BoxShape.circle,
                          border: Border.all(color: TC.hero, width: 2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (seek == null) return bars;
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        key: const Key('choir_wave'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => seek(d.localPosition.dx / box.maxWidth),
        onHorizontalDragUpdate: (d) => seek(d.localPosition.dx / box.maxWidth),
        child: bars,
      ),
    );
  }
}

/// Lime round play control on the dark player.
class LimePlay extends StatelessWidget {
  const LimePlay({
    super.key,
    required this.playing,
    required this.label,
    required this.onTap,
    this.busy = false,
  });
  final bool playing;
  final bool busy;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: Material(
      color: TC.sun,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: busy
              ? Padding(
                  padding: EdgeInsets.all(14),
                  child: CircularProgressIndicator(
                    color: TC.onSun,
                    strokeWidth: 2.4,
                  ),
                )
              : Icon(playing ? Ic.pause : Ic.play, color: TC.onSun, size: 20),
        ),
      ),
    ),
  );
}

class Caption extends StatelessWidget {
  const Caption(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
    child: Semantics(header: true, child: Text(text, style: TT.caps)),
  );
}

class ChoirRow extends StatelessWidget {
  const ChoirRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
    this.onTap,
    this._color,
    this.tint,
  });

  /// Stands in for the icon tile (the serif rank on the range board).
  final Widget? leading;
  final Color? _color;
  Color get color => _color ?? TC.card;

  /// Figma 86: a pastel row without the icon tile (the members list).
  final Color? tint;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final plain = color == TC.card;
    final ink = TC.contrastOn(tint ?? color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: AppCard(
        padding: EdgeInsets.all(plain ? 16 : 20),
        onTap: onTap,
        color: tint ?? color,
        radius: plain ? 18 : 20,
        child: Row(
          children: [
            if (leading != null)
              leading!
            else if (tint != null)
              const SizedBox.shrink()
            else if (plain)
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: TC.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: TC.primary, size: 18),
              )
            else
              Icon(icon, color: ink, size: 29),
            SizedBox(
              width: leading == null && tint != null ? 0 : (plain ? 13 : 14),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TT.title.copyWith(color: ink)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: TT.small.copyWith(
                        color: plain ? TC.muted : ink,
                        fontSize: plain ? 11 : 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                (onTap == null
                    ? const SizedBox.shrink()
                    : plain
                    ? Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: TC.primarySoft,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Ic.chevronRight,
                          color: TC.primary,
                          size: 16,
                        ),
                      )
                    : Icon(Ic.arrowUpRight, color: ink, size: 20)),
          ],
        ),
      ),
    );
  }
}

InputDecoration choirField(String label) => InputDecoration(
  labelText: label.isEmpty ? null : label,
  hintStyle: TextStyle(color: TC.muted, fontSize: 15, height: 1.5),
  contentPadding: const EdgeInsets.all(16),
  filled: true,
  fillColor: TC.card,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: TC.line),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: TC.line),
  ),
);

void toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

String clockText(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Where a share sheet anchors on iPad.
Rect? shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  return box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null;
}

/// Part choice used by joining; an extra [none] label adds an empty choice.
class PartChips extends StatelessWidget {
  const PartChips({
    super.key,
    required this.selected,
    required this.onTap,
    this.parts = ChoirPart.values,
  });
  final Set<ChoirPart> selected;
  final ValueChanged<ChoirPart> onTap;
  final List<ChoirPart> parts;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final p in parts)
          OptionChip(
            key: Key('part_chip_${p.name}'),
            label: text.partName(p),
            selected: selected.contains(p),
            onTap: () => onTap(p),
          ),
      ],
    );
  }
}
