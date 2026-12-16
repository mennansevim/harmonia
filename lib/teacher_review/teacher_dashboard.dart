import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/result_history.dart';
import '../trainer/app/scope.dart';
import '../trainer/audio/trainer_audio.dart';
import '../trainer/state/trainer_store.dart';
import '../trainer/ui/kit.dart';
import 'file_download.dart';
import 'review_catalog.dart';
import 'review_notes.dart';
import 'review_storage.dart';

/// Teacher review dashboard (REVIEW-01). The app's own screens run on the
/// right inside a phone-sized frame; the left lists every step flat, with
/// the teacher's order, status and note.
///
/// The phone frame's navigator is the app's only [Navigator], so dialogs
/// and sheets of the real screens open inside the frame. The dashboard
/// itself therefore uses no routes (no dialogs, no dropdown menus): its
/// panels open inline.
class TeacherDashboardApp extends StatefulWidget {
  const TeacherDashboardApp({
    super.key,
    required this.store,
    required this.audio,
    required this.history,
    this.storage,
    this.liveAudio = true,
  });
  final TrainerStore store;
  final TrainerAudio audio;
  final ResultHistoryRepository history;
  final ReviewStorage? storage;
  final bool liveAudio;

  @override
  State<TeacherDashboardApp> createState() => _TeacherDashboardAppState();
}

class _TeacherDashboardAppState extends State<TeacherDashboardApp> {
  final _phone = GlobalKey<NavigatorState>();
  final _current = ValueNotifier<ReviewItem?>(null);

  void _open(ReviewItem item, {ReviewPart? part}) {
    final nav = _phone.currentState;
    if (nav == null) return;
    widget.audio.stop();
    nav.popUntil((r) => r.isFirst);
    _current.value = item;
    nav.push(MaterialPageRoute<void>(builder: part?.open ?? item.open));
  }

  void _home() {
    widget.audio.stop();
    _phone.currentState?.popUntil((r) => r.isFirst);
    _current.value = null;
  }

  @override
  Widget build(BuildContext context) => TrainerScope(
    store: widget.store,
    audio: widget.audio,
    history: widget.history,
    liveAudio: widget.liveAudio,
    child: MaterialApp(
      title: 'Vocalart · Öğretmen inceleme',
      debugShowCheckedModeBanner: false,
      theme: trainerTheme(),
      navigatorKey: _phone,
      home: const _PhoneIdle(),
      builder: (context, phone) => Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (_) => _Dashboard(
              // The app's theme stays inside the frame; the dashboard has a
              // plain desktop theme (the app's full-width buttons would not
              // fit a toolbar).
              phone: Theme(data: trainerTheme(), child: phone!),
              current: _current,
              onOpen: _open,
              onHome: _home,
              storage: widget.storage ?? ReviewStorage(),
              store: widget.store,
            ),
          ),
        ],
      ),
    ),
  );
}

class _PhoneIdle extends StatelessWidget {
  const _PhoneIdle();
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_outlined, size: 48, color: TC.primary),
            const SizedBox(height: 16),
            Text(
              'Soldaki listeden bir adım seç.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TC.ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ekran burada, uygulamadaki haliyle açılır. Dokunma, dinleme '
              've mikrofon adımları tarayıcıda da çalışır.',
              textAlign: TextAlign.center,
              style: TextStyle(color: TC.muted, fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    ),
  );
}

enum _InputFilter { all, microphone, screen }

class _Dashboard extends StatefulWidget {
  const _Dashboard({
    required this.phone,
    required this.current,
    required this.onOpen,
    required this.onHome,
    required this.storage,
    required this.store,
  });
  final Widget phone;
  final ValueNotifier<ReviewItem?> current;
  final void Function(ReviewItem item, {ReviewPart? part}) onOpen;
  final VoidCallback onHome;
  final ReviewStorage storage;
  final TrainerStore store;

  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  late final List<ReviewItem> _catalog = buildReviewCatalog();
  late final Map<String, ReviewItem> _byId = {
    for (final i in _catalog) i.id: i,
  };
  late final List<String> _appOrder = [for (final i in _catalog) i.id];
  ReviewNotes _notes = ReviewNotes();
  List<String> _shown = const [];
  bool _loaded = false;
  Timer? _saveTimer;
  String _saved = '';

  // Filters.
  String _query = '';
  String? _group;
  _InputFilter _input = _InputFilter.all;
  ReviewStatus? _status;

  // Inline panels.
  bool _showTools = false;
  String? _expanded;
  final _importText = TextEditingController();
  String? _importError;
  String? _exportPreview;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    widget.storage.load().then((notes) {
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _shown = notes.resolve(_appOrder);
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    if (_loaded) widget.storage.save(_withOrder());
    _importText.dispose();
    super.dispose();
  }

  ReviewNotes _withOrder() {
    _notes.order
      ..clear()
      ..addAll(_shown);
    return _notes;
  }

  void _changed() {
    setState(() {});
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () async {
      await widget.storage.save(_withOrder());
      if (mounted) {
        setState(() => _saved = 'Kaydedildi ${_clock(DateTime.now())}');
      }
    });
  }

  static String _clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  bool get _filtering =>
      _query.isNotEmpty ||
      _group != null ||
      _input != _InputFilter.all ||
      _status != null;

  List<String> get _visible => [
    for (final id in _shown)
      if (_matches(_byId[id]!)) id,
  ];

  bool _matches(ReviewItem item) {
    if (_group != null && item.group.id != _group) return false;
    if (_input == _InputFilter.microphone &&
        item.input != ReviewInput.microphone) {
      return false;
    }
    if (_input == _InputFilter.screen && item.input == ReviewInput.microphone) {
      return false;
    }
    if (_status != null && _notes.noteOf(item.id).status != _status) {
      return false;
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      final note = _notes.noteOf(item.id).text.toLowerCase();
      if (![
            item.title,
            item.subtitle,
            item.path,
            item.group.title,
            item.kind,
          ].any((s) => s.toLowerCase().contains(q)) &&
          !note.contains(q)) {
        return false;
      }
    }
    return true;
  }

  void _move(String id, int delta) {
    final visible = _visible;
    final at = visible.indexOf(id);
    final to = at + delta;
    if (at < 0 || to < 0 || to >= visible.length) return;
    _moveBefore(id, delta < 0 ? visible[to] : null, after: visible[to]);
  }

  /// Moves [id] next to a visible neighbour in the full order.
  void _moveBefore(String id, String? before, {required String after}) {
    _shown = [..._shown]..remove(id);
    if (before != null) {
      _shown.insert(_shown.indexOf(before), id);
    } else {
      _shown.insert(_shown.indexOf(after) + 1, id);
    }
    _changed();
  }

  void _moveTo(String id, int position) {
    _shown = [..._shown]..remove(id);
    _shown.insert((position - 1).clamp(0, _shown.length), id);
    _changed();
  }

  void _reorder(int oldIndex, int newIndex) {
    final list = [..._shown];
    final id = list.removeAt(oldIndex);
    list.insert(newIndex, id);
    _shown = list;
    _changed();
  }

  List<ReportRow> _reportRows() {
    final moved = ReviewNotes.moved(_appOrder, _shown);
    return [
      for (final id in _shown)
        (
          id: id,
          group: _byId[id]!.group.title,
          path: _byId[id]!.path,
          title: _byId[id]!.title,
          movedFrom: moved[id],
        ),
    ];
  }

  String _stamp() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}-${two(n.hour)}${two(n.minute)}';
  }

  Future<void> _exportMarkdown() async {
    final md = reviewMarkdown(_withOrder(), _reportRows(), now: DateTime.now());
    if (canDownloadFiles) {
      downloadTextFile(
        'vocalart-ogretmen-inceleme-${_stamp()}.md',
        md,
        mime: 'text/markdown',
      );
    }
    setState(() {
      _exportPreview = md;
      _copied = false;
    });
    // Best effort: a browser may refuse clipboard access.
    try {
      await Clipboard.setData(ClipboardData(text: md));
      if (mounted) setState(() => _copied = true);
    } catch (_) {}
  }

  void _exportJson() {
    final json = _withOrder().encode();
    if (canDownloadFiles) {
      downloadTextFile(
        'vocalart-ogretmen-inceleme-${_stamp()}.json',
        json,
        mime: 'application/json',
      );
    } else {
      Clipboard.setData(ClipboardData(text: json)).catchError((_) {});
    }
  }

  void _import() {
    try {
      final notes = ReviewNotes.decode(_importText.text);
      _notes = notes;
      _shown = notes.resolve(_appOrder);
      _importText.clear();
      _importError = null;
      _changed();
    } on FormatException catch (e) {
      setState(() => _importError = 'Dosya okunamadı: ${e.message}');
    }
  }

  void _resetOrder() {
    _shown = [..._appOrder];
    _changed();
  }

  static ThemeData _theme() {
    final app = trainerTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: TC.primary),
      textTheme: app.textTheme,
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: _theme(),
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 980;
    final phone = _PhoneFrame(
      phone: widget.phone,
      current: widget.current,
      onHome: widget.onHome,
      store: widget.store,
    );
    return Material(
      color: const Color(0xFFF3F6FA),
      child: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: narrow
                  ? Column(
                      children: [
                        SizedBox(height: 520, child: phone),
                        Expanded(child: _listPane()),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _listPane()),
                        SizedBox(width: 460, child: phone),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final done = _shown
        .where((id) => _notes.noteOf(id).status != ReviewStatus.pending)
        .length;
    final total = _shown.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 280),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Vocalart · Öğretmen inceleme panosu',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: TC.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$total adım · $done incelendi'
                      '${_saved.isEmpty ? '' : ' · $_saved'}',
                      style: TextStyle(fontSize: 13, color: TC.muted),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 220,
                    child: _Field(
                      key: const Key('reviewer'),
                      initial: _notes.reviewer,
                      hint: 'İnceleyen öğretmen',
                      loaded: _loaded,
                      onChanged: (v) {
                        _notes.reviewer = v;
                        _changed();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    key: const Key('export_md'),
                    onPressed: _loaded ? _exportMarkdown : null,
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Raporu indir'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const Key('tools'),
                    onPressed: () => setState(() => _showTools = !_showTools),
                    icon: Icon(
                      _showTools ? Icons.expand_less : Icons.tune,
                      size: 18,
                    ),
                    label: const Text('Araçlar'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 4,
              backgroundColor: const Color(0xFFE2E8F0),
            ),
          ),
          const SizedBox(height: 10),
          _notice(),
          if (_showTools) _tools(),
          if (_exportPreview != null) _exportPanel(),
        ],
      ),
    );
  }

  Widget _notice() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7E6),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFF5D9A6)),
    ),
    child: const Text(
      'Bu pano uygulamanın gerçek ekranlarını tarayıcıda açar. Tarayıcı '
      'mikrofonu ve gecikmesi telefondan farklıdır: buradaki ölçümler cihaz '
      'doğrulaması değildir ve hiçbir sonuç kaydedilmez. Notlar ve sıra yalnız '
      'bu tarayıcıda saklanır; bitince "Raporu indir" ile dosyayı gönderin.',
      style: TextStyle(fontSize: 12.5, height: 1.35, color: Color(0xFF7A5200)),
    ),
  );

  Widget _tools() => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Wrap(
      spacing: 16,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        SizedBox(
          width: 420,
          child: _Field(
            key: const Key('general_note'),
            initial: _notes.general,
            hint: 'Akışın geneli hakkında not',
            loaded: _loaded,
            maxLines: 4,
            onChanged: (v) {
              _notes.general = v;
              _changed();
            },
          ),
        ),
        SizedBox(
          width: 420,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('import_text'),
                controller: _importText,
                maxLines: 3,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  isDense: true,
                  border: const OutlineInputBorder(),
                  hintText: 'Yedek (JSON) içeriğini buraya yapıştır',
                  errorText: _importError,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: _import,
                    child: const Text('Yedeği içe al'),
                  ),
                  OutlinedButton(
                    onPressed: _exportJson,
                    child: const Text('Yedek indir (JSON)'),
                  ),
                  OutlinedButton(
                    key: const Key('reset_order'),
                    onPressed: _resetOrder,
                    child: const Text('Sırayı uygulamaya döndür'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _exportPanel() => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Container(
      constraints: const BoxConstraints(maxHeight: 220),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    if (canDownloadFiles) 'Rapor dosyası indirildi.',
                    if (_copied) 'Metin panoya da kopyalandı.',
                    if (!canDownloadFiles && !_copied)
                      'Metni aşağıdan seçip kopyalayabilirsin.',
                  ].join(' '),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Kapat',
                onPressed: () => setState(() => _exportPreview = null),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: SelectableText(
                _exportPreview!,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _listPane() {
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    final visible = _visible;
    final groups = <ReviewGroup>[];
    for (final i in _catalog) {
      if (!groups.any((g) => g.id == i.group.id)) groups.add(i.group);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('search'),
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: const InputDecoration(
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 20),
                  hintText: 'Adım, seviye ya da notta ara',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('Tümü', _group == null, () => _group = null),
                    for (final g in groups)
                      _chip(g.title, _group == g.id, () => _group = g.id),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 0,
                children: [
                  _chip(
                    'Her giriş',
                    _input == _InputFilter.all,
                    () => _input = _InputFilter.all,
                  ),
                  _chip(
                    '🎤 Mikrofonlu',
                    _input == _InputFilter.microphone,
                    () => _input = _InputFilter.microphone,
                  ),
                  _chip(
                    'Ekranda',
                    _input == _InputFilter.screen,
                    () => _input = _InputFilter.screen,
                  ),
                  const SizedBox(width: 12),
                  _chip('Her durum', _status == null, () => _status = null),
                  for (final s in ReviewStatus.values)
                    _chip(s.label, _status == s, () => _status = s),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _filtering
                    ? '${visible.length} adım gösteriliyor · süzgeç açıkken '
                          'sürükleme kapalı, oklarla taşıyabilirsin'
                    : 'Sürükle ya da oklarla sırayı değiştir; sıra numarasına '
                          'dokunup yeni sıra yazabilirsin.',
                style: TextStyle(fontSize: 12, color: TC.muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<ReviewItem?>(
            valueListenable: widget.current,
            builder: (context, current, _) {
              final moved = ReviewNotes.moved(_appOrder, _shown);
              Widget row(int index, String id) => _Row(
                key: ValueKey(id),
                index: _shown.indexOf(id),
                visibleIndex: index,
                item: _byId[id]!,
                note: _notes.noteOf(id),
                movedFrom: moved[id],
                showGroup:
                    index == 0 ||
                    _byId[visible[index - 1]]!.group.id != _byId[id]!.group.id,
                active: current?.id == id,
                expanded: _expanded == id,
                draggable: !_filtering,
                onExpand: () =>
                    setState(() => _expanded = _expanded == id ? null : id),
                onOpen: ([part]) => widget.onOpen(_byId[id]!, part: part),
                onStatus: (s) {
                  _notes.setNote(id, _notes.noteOf(id).copyWith(status: s));
                  _changed();
                },
                onNote: (t) {
                  _notes.setNote(id, _notes.noteOf(id).copyWith(text: t));
                  _changed();
                },
                onUp: () => _move(id, -1),
                onDown: () => _move(id, 1),
                onMoveTo: (p) => _moveTo(id, p),
              );
              final footer = _Exclusions(key: const Key('exclusions'));
              if (_filtering) {
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                  itemCount: visible.length + 1,
                  itemBuilder: (context, i) =>
                      i == visible.length ? footer : row(i, visible[i]),
                );
              }
              return ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                buildDefaultDragHandles: false,
                itemCount: visible.length,
                onReorderItem: _reorder,
                footer: footer,
                itemBuilder: (context, i) => row(i, visible[i]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 6, bottom: 4),
    child: ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12.5)),
      selected: selected,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => setState(onTap),
    ),
  );
}

/// A text field that keeps its own controller, seeded once loaded.
class _Field extends StatefulWidget {
  const _Field({
    super.key,
    required this.initial,
    required this.hint,
    required this.loaded,
    required this.onChanged,
    this.maxLines = 1,
  });
  final String initial;
  final String hint;
  final bool loaded;
  final int maxLines;
  final ValueChanged<String> onChanged;
  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final _c = TextEditingController(text: widget.initial);
  @override
  void didUpdateWidget(_Field old) {
    super.didUpdateWidget(old);
    if (!old.loaded && widget.loaded) _c.text = widget.initial;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    maxLines: widget.maxLines,
    minLines: 1,
    onChanged: widget.onChanged,
    style: const TextStyle(fontSize: 13.5),
    decoration: InputDecoration(
      isDense: true,
      hintText: widget.hint,
      border: const OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
  );
}

Color _statusColor(ReviewStatus s) => switch (s) {
  ReviewStatus.pending => const Color(0xFF94A3B8),
  ReviewStatus.ok => const Color(0xFF16A34A),
  ReviewStatus.change => const Color(0xFFD97706),
  ReviewStatus.remove => const Color(0xFFDC2626),
};

class _Row extends StatefulWidget {
  const _Row({
    super.key,
    required this.index,
    required this.visibleIndex,
    required this.item,
    required this.note,
    required this.movedFrom,
    required this.showGroup,
    required this.active,
    required this.expanded,
    required this.draggable,
    required this.onExpand,
    required this.onOpen,
    required this.onStatus,
    required this.onNote,
    required this.onUp,
    required this.onDown,
    required this.onMoveTo,
  });
  final int index;
  final int visibleIndex;
  final ReviewItem item;
  final ReviewNote note;
  final int? movedFrom;
  final bool showGroup;
  final bool active;
  final bool expanded;
  final bool draggable;
  final VoidCallback onExpand;
  final void Function([ReviewPart? part]) onOpen;
  final ValueChanged<ReviewStatus> onStatus;
  final ValueChanged<String> onNote;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final ValueChanged<int> onMoveTo;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  late final _note = TextEditingController(text: widget.note.text);
  bool _editingPosition = false;
  final _position = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final status = widget.note.status;
    final hasNote = widget.note.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showGroup)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Text(
              item.group.title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
                color: TC.primaryDeep,
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: widget.active ? TC.primary : const Color(0xFFE2E8F0),
              width: widget.active ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: _statusColor(status),
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(9),
                        ),
                      ),
                    ),
                    if (widget.draggable)
                      ReorderableDragStartListener(
                        index: widget.visibleIndex,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              Icons.drag_indicator,
                              size: 20,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 8),
                    _positionCell(),
                    Expanded(child: _body(item, hasNote)),
                    _actions(),
                  ],
                ),
              ),
              if (widget.expanded) _details(item, status),
            ],
          ),
        ),
      ],
    );
  }

  Widget _positionCell() => SizedBox(
    width: 52,
    child: Center(
      child: _editingPosition
          ? TextField(
              controller: _position,
              autofocus: true,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(isDense: true),
              onSubmitted: (v) {
                final p = int.tryParse(v);
                setState(() => _editingPosition = false);
                if (p != null) widget.onMoveTo(p);
              },
              onTapOutside: (_) => setState(() => _editingPosition = false),
            )
          : Tooltip(
              message: 'Yeni sıra yazmak için dokun',
              child: InkWell(
                onTap: () => setState(() {
                  _position.text = '${widget.index + 1}';
                  _editingPosition = true;
                }),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    '${widget.index + 1}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: TC.ink,
                    ),
                  ),
                ),
              ),
            ),
    ),
  );

  Widget _body(ReviewItem item, bool hasNote) => InkWell(
    onTap: widget.onExpand,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(item.path, style: TextStyle(fontSize: 12, color: TC.muted)),
              _tag(item.kind, const Color(0xFFEEF2FF), const Color(0xFF3730A3)),
              if (item.input == ReviewInput.microphone)
                _tag(
                  '🎤 mikrofon',
                  const Color(0xFFFFF1F2),
                  const Color(0xFF9F1239),
                ),
              if (widget.movedFrom != null)
                _tag(
                  'taşındı · uygulamada ${widget.movedFrom! + 1}.',
                  const Color(0xFFFFFBEB),
                  const Color(0xFF92400E),
                ),
              if (widget.note.status != ReviewStatus.pending)
                _tag(
                  widget.note.status.label,
                  _statusColor(widget.note.status).withValues(alpha: 0.12),
                  _statusColor(widget.note.status),
                ),
              if (hasNote)
                const Icon(
                  Icons.sticky_note_2_outlined,
                  size: 15,
                  color: Color(0xFF64748B),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: TC.ink,
            ),
          ),
          if (item.subtitle.isNotEmpty)
            Text(
              item.subtitle,
              maxLines: widget.expanded ? 4 : 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: TC.body),
            ),
          if (hasNote && !widget.expanded)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '“${widget.note.text.trim()}”',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF475569),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _actions() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _mini(Icons.keyboard_arrow_up, 'Yukarı taşı', widget.onUp),
            _mini(Icons.keyboard_arrow_down, 'Aşağı taşı', widget.onDown),
          ],
        ),
        const SizedBox(width: 4),
        FilledButton.tonal(
          key: Key('open_${widget.item.id}'),
          onPressed: widget.onOpen,
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: const Text('Aç'),
        ),
      ],
    ),
  );

  Widget _mini(IconData icon, String tip, VoidCallback onTap) => Tooltip(
    message: tip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Icon(icon, size: 20, color: const Color(0xFF64748B)),
    ),
  );

  Widget _details(ReviewItem item, ReviewStatus status) => Container(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (item.parts.isNotEmpty) ...[
          Text(
            'Kontrolün bölümleri (her biri ayrı da açılır):',
            style: TextStyle(fontSize: 12.5, color: TC.muted),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final part in item.parts)
                ActionChip(
                  avatar: Icon(
                    part.input == ReviewInput.microphone
                        ? Icons.mic_none
                        : Icons.play_arrow,
                    size: 16,
                  ),
                  label: Text(
                    part.title,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  onPressed: () => widget.onOpen(part),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in ReviewStatus.values)
              ChoiceChip(
                key: Key('status_${item.id}_${s.name}'),
                label: Text(s.label, style: const TextStyle(fontSize: 12.5)),
                selected: status == s,
                selectedColor: _statusColor(s).withValues(alpha: 0.18),
                onSelected: (_) => widget.onStatus(s),
              ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          key: Key('note_${item.id}'),
          controller: _note,
          minLines: 2,
          maxLines: 6,
          onChanged: widget.onNote,
          style: const TextStyle(fontSize: 13.5),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Bu adım için not: içerik, sıra, zorluk, yönerge…',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Kimlik: ${item.id}',
          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
        ),
      ],
    ),
  );

  Widget _tag(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg),
    ),
  );
}

class _Exclusions extends StatelessWidget {
  const _Exclusions({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BU PANODA OLMAYANLAR',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w800,
            color: TC.muted,
          ),
        ),
        const SizedBox(height: 8),
        for (final e in reviewExclusions)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${e.title}: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: e.reason),
                ],
              ),
              style: TextStyle(fontSize: 13, color: TC.body),
            ),
          ),
      ],
    ),
  );
}

/// Ranges the teacher can set without the range test, so the singing steps
/// open at once. "Ölçülmedi" sends a singing step to the range test first.
const _rangePresets = [
  ('Ölçülmedi', null),
  ('Pes ses (La2–Mi4)', '45-64'),
  ('Orta (Do3–Sol4)', '48-67'),
  ('Tiz ses (Sol3–Do5)', '55-72'),
];

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({
    required this.phone,
    required this.current,
    required this.onHome,
    required this.store,
  });
  final Widget phone;
  final ValueNotifier<ReviewItem?> current;
  final VoidCallback onHome;
  final TrainerStore store;

  static const _size = Size(390, 844);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFE8EEF5),
        border: Border(left: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          ValueListenableBuilder<ReviewItem?>(
            valueListenable: current,
            builder: (context, item, _) => Row(
              children: [
                Expanded(
                  child: Text(
                    item == null
                        ? 'Telefon önizlemesi'
                        : '${item.path} · ${item.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: TC.ink,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                TextButton.icon(
                  key: const Key('phone_home'),
                  onPressed: onHome,
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Kapat'),
                ),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: store,
            builder: (context, _) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Text(
                    'Ses aralığı: ',
                    style: TextStyle(fontSize: 12, color: TC.muted),
                  ),
                  for (final (label, value) in _rangePresets)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: ChoiceChip(
                        label: Text(
                          label,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        visualDensity: VisualDensity.compact,
                        selected: store.koroRange == value,
                        onSelected: (_) {
                          store.koroRange = value;
                          store.save();
                        },
                      ),
                    ),
                  if (store.koroRange != null &&
                      !_rangePresets.any((p) => p.$2 == store.koroRange))
                    Text(
                      'ölçülen: ${store.koroRange}',
                      style: TextStyle(fontSize: 12, color: TC.primaryDeep),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FittedBox(
              child: Container(
                width: _size.width + 20,
                height: _size.height + 20,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(44),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: MediaQuery(
                    data: media.copyWith(
                      size: _size,
                      padding: const EdgeInsets.only(top: 20, bottom: 16),
                      viewPadding: const EdgeInsets.only(top: 20, bottom: 16),
                      viewInsets: EdgeInsets.zero,
                      textScaler: TextScaler.noScaling,
                    ),
                    child: SizedBox.fromSize(size: _size, child: phone),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
