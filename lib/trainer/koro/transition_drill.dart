import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../domain/music.dart';
import '../ui/kit.dart';

/// Whether the sheet may point at a transition from the last round's
/// note-by-note comparison. Closed: the suggestion waits for a
/// real-microphone check (AGENTS.md; CURRENT_ROADMAP 2026-12-05). The rule
/// below is built and tested so the check has something to validate.
const transitionSuggestionEnabled = false;

/// One reference note of the last round, as the alignment saw it.
/// [unclear] covers octave errors, notes not heard and retries: none of
/// them is a reliable pitch error to practise from.
enum TransitionNote { matched, off, unclear }

/// The transition to suggest from the last round, or null.
///
/// Only a note sung off-pitch ([TransitionNote.off]) counts. Preferred: the
/// first step from a matched note into an off note (the jump that went
/// wrong). Otherwise the step into the first off note; an off first note
/// suggests the opening step. Any unclear note in the round, or no off
/// note, suggests nothing: the learner picks by hand.
int? suggestTransition(List<TransitionNote> notes) {
  if (notes.length < 2) return null;
  if (notes.contains(TransitionNote.unclear)) return null;
  for (var i = 0; i + 1 < notes.length; i++) {
    if (notes[i] == TransitionNote.matched &&
        notes[i + 1] == TransitionNote.off) {
      return i;
    }
  }
  final first = notes.indexOf(TransitionNote.off);
  if (first < 0) return null;
  return first == 0 ? 0 : first - 1;
}

/// Two-note transition rehearsal: a practice aid on the melody echo screen.
/// The learner picks two neighbouring notes of the current melody, hears
/// them (slowly or at the normal tempo), sings them with the microphone
/// off, and goes back to the whole melody. Nothing here is measured or
/// recorded: no score, XP, level unlock, mastery or review entry. Hidden on
/// the exam route like the other study aids. The first version is a manual
/// choice; suggesting a transition from the alignment waits for a
/// real-microphone check.
class TransitionDrillSheet extends StatefulWidget {
  const TransitionDrillSheet({
    super.key,
    required this.notes,
    required this.notation,
    required this.onPlay,
    this.suggested,
  });

  /// A transition [suggestTransition] picked from the last round; shown as
  /// a hint, never selected for the learner. Null when closed or unsure.
  final int? suggested;

  /// The melody as it is placed on the screen (MIDI).
  final List<int> notes;
  final NoteNotation notation;

  /// Plays the transition that starts at the index, slowly when asked.
  final void Function(int index, {required bool slow}) onPlay;

  @override
  State<TransitionDrillSheet> createState() => _TransitionDrillSheetState();
}

class _TransitionDrillSheetState extends State<TransitionDrillSheet> {
  int? _selected;

  String _name(int i) => PitchClass.midiName(widget.notes[i], widget.notation);

  void _pick(int i) {
    setState(() => _selected = i);
    widget.onPlay(i, slow: true);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final height = MediaQuery.sizeOf(context).height;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height * 0.8),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr('İki notayı çalış', 'Practise two notes'),
              key: const Key('drill_title'),
              style: TT.h3,
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Zorlandığın geçişi seç, yavaş dinle ve söyle. Sonra bütün ezgiye dön. Mikrofon kapalı; bu prova puan, seviye veya tekrar kaydı üretmez.',
                'Pick the step you find hard, listen slowly and sing it. Then go back to the whole melody. The microphone is off; this practice makes no score, level or review entry.',
              ),
              style: TT.small,
            ),
            if (widget.suggested case final s?
                when s >= 0 && s + 1 < widget.notes.length) ...[
              const SizedBox(height: 10),
              Text(
                tr(
                  'Son turda ${_name(s + 1)} kaydı: ${_name(s)} → ${_name(s + 1)} geçişini çalışabilirsin.',
                  'Last round ${_name(s + 1)} slipped: you could practise ${_name(s)} → ${_name(s + 1)}.',
                ),
                key: const Key('drill_suggestion'),
                style: TT.small.copyWith(
                  color: TC.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 14),
            for (var i = 0; i + 1 < widget.notes.length; i++)
              ChoiceTile(
                key: Key('drill_pair_$i'),
                label: '${_name(i)} → ${_name(i + 1)}',
                trailing: widget.suggested == i
                    ? tr('öneri', 'suggested')
                    : tr('${i + 1}–${i + 2}. nota', 'notes ${i + 1}–${i + 2}'),
                selected: selected == i,
                multi: false,
                onTap: () => _pick(i),
              ),
            if (selected != null) ...[
              const SizedBox(height: 4),
              Semantics(
                liveRegion: true,
                child: Text(
                  tr(
                    'Dinledikten sonra ${_name(selected)} → ${_name(selected + 1)} geçişini sen söyle.',
                    'After listening, sing ${_name(selected)} → ${_name(selected + 1)} yourself.',
                  ),
                  key: const Key('drill_cue'),
                  textAlign: TextAlign.center,
                  style: TT.small,
                ),
              ),
              const SizedBox(height: 12),
              BigButton(
                key: const Key('drill_play_slow'),
                label: tr('Yavaş dinle', 'Listen slowly'),
                icon: Ic.volume2,
                onPressed: () => widget.onPlay(selected, slow: true),
              ),
              const SizedBox(height: 8),
              SoftButton(
                key: const Key('drill_play'),
                label: tr('Normal hızda dinle', 'Listen at normal speed'),
                onPressed: () => widget.onPlay(selected, slow: false),
              ),
            ],
            const SizedBox(height: 8),
            TextLink(
              tr('Bütün ezgiye dön', 'Back to the whole melody'),
              key: const Key('drill_back'),
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
