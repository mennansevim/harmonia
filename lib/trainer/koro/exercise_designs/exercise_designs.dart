import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import 'd01_showcase.dart';
import 'd02_playlist.dart';
import 'd03_stats.dart';
import 'd04_tasks.dart';
import 'd05_pastel.dart';
import 'd06_subjects.dart';
import 'd07_stage.dart';
import 'd08_week.dart';
import 'd09_browse.dart';
import 'd10_compact.dart';

/// DESIGN-EX10: ten design studies of the Exercises page. Each is an
/// original reading of a layout in the Envato kits the user supplied
/// (Music Education, Tech Education & Learning, Click Learning, Geniuses,
/// Music App); no kit artwork, font or icon is copied. All read the real
/// catalog (`exerciseEntries`) and keep the production keys.
enum ExerciseDesign {
  showcase,
  playlist,
  stats,
  tasks,
  pastel,
  subjects,
  stage,
  week,
  browse,
  compact;

  int get number => index + 1;

  String get title => switch (this) {
    showcase => tr('Vitrin', 'Showcase'),
    playlist => tr('Çalma listesi', 'Playlist'),
    stats => tr('Pano', 'Dashboard'),
    tasks => tr('Görevler', 'Tasks'),
    pastel => tr('Pastel deste', 'Pastel deck'),
    subjects => tr('Konular', 'Subjects'),
    stage => tr('Mavi sahne', 'Blue stage'),
    week => tr('Haftalık şerit', 'Week strip'),
    browse => tr('Göz at', 'Browse'),
    compact => tr('Kompakt liste', 'Compact list'),
  };

  /// The kit screen the study reads.
  String get source => switch (this) {
    showcase => 'Music Education · Home',
    playlist => 'Music Education · Overview',
    stats => 'Music Education · Statistic',
    tasks => 'Tech Education & Learning',
    pastel => 'Click Learning · Home',
    subjects => 'Click Learning · Subjects',
    stage => 'Geniuses · All Course',
    week => 'Geniuses · Home',
    browse => 'Music App · Browse',
    compact => 'Click Learning + Music Education · list rows',
  };

  Widget build() => switch (this) {
    showcase => const ExerciseDesignShowcase(),
    playlist => const ExerciseDesignPlaylist(),
    stats => const ExerciseDesignStats(),
    tasks => const ExerciseDesignTasks(),
    pastel => const ExerciseDesignPastel(),
    subjects => const ExerciseDesignSubjects(),
    stage => const ExerciseDesignStage(),
    week => const ExerciseDesignWeek(),
    browse => const ExerciseDesignBrowse(),
    compact => const ExerciseDesignCompact(),
  };
}

/// Shows one study at a time with a numbered picker on top; the study
/// below is fully usable (filters, search, taps open the real screens).
class ExerciseDesignGallery extends StatefulWidget {
  const ExerciseDesignGallery({
    super.key,
    this.initial = ExerciseDesign.showcase,
  });
  final ExerciseDesign initial;
  @override
  State<ExerciseDesignGallery> createState() => _GalleryState();
}

class _GalleryState extends State<ExerciseDesignGallery> {
  late var _design = widget.initial;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: Column(
      children: [
        Material(
          color: TC.card,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: ListView(
                key: const Key('design_picker'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  for (final d in ExerciseDesign.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        key: Key('design_${d.number}'),
                        label: Text('${d.number} · ${d.title}'),
                        selected: d == _design,
                        onSelected: (_) => setState(() => _design = d),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: KeyedSubtree(key: ValueKey(_design), child: _design.build()),
          ),
        ),
      ],
    ),
  );
}
