import '../domain/daily_goals.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../application/practice_preferences.dart';
import '../../application/practice_reminder.dart';
import '../../application/research_log.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/app/choir_tab.dart';
import '../../choir/data/choir_store.dart';
import '../app/scope.dart';
import '../audio/synth.dart';
import '../domain/music.dart';
import '../domain/placement.dart';
import '../domain/trainers.dart';
import '../home/home_shell.dart';
import '../home/daily_route.dart';
import '../state/trainer_store.dart';
import '../stats/stats_tab.dart';
import '../ui/kit.dart';
import '../ui/round_streak.dart';
import '../prepare/mic_check_screen.dart';
import 'mascot_picker_screen.dart';
import 'premium_sheet.dart';
import 'review_pilot_screen.dart';
import '../ui/mascot_characters.dart';
import '../../domain/audio/mic_check.dart';
import '../../domain/lang.dart';

String get appVersionLabel => tr('Sürüm 1.0 (beta)', 'Version 1.0 (beta)');

String? _rangeLabel(TrainerStore store) {
  final r = store.koroRange?.split('-').map(int.tryParse).toList();
  if (r == null || r.length != 2 || r.contains(null)) return null;
  return '${PitchClass.midiName(r[0]!, store.notation)} – ${PitchClass.midiName(r[1]!, store.notation)}';
}

/// Turns the daily reminder on/off and mirrors the outcome in the store.
Future<String?> setReminder(BuildContext context, bool on) async {
  final scope = TrainerScope.of(context);
  final reminders = scope.reminders;
  if (reminders == null) {
    return tr(
      'Bildirimler bu cihazda kullanılamıyor.',
      'Notifications are not available on this device.',
    );
  }
  final outcome = on
      ? await reminders.enable(PracticeReminderTime(hour: 19, minute: 0))
      : await reminders.disable();
  switch (outcome) {
    case ReminderUpdateOutcome.enabled:
      scope.store.notifications = true;
    case ReminderUpdateOutcome.disabled:
      scope.store.notifications = false;
    case ReminderUpdateOutcome.denied:
      scope.store.notifications = false;
      scope.store.save();
      return tr(
        'Bildirim izni verilmedi. iOS Ayarlar\'dan açabilirsin.',
        'Notification permission was not given. You can turn it on in iOS Settings.',
      );
    case ReminderUpdateOutcome.unavailable:
    case ReminderUpdateOutcome.failed:
    case ReminderUpdateOutcome.busy:
      scope.store.save();
      return tr(
        'Hatırlatıcı şu an ayarlanamadı.',
        'The reminder could not be set right now.',
      );
  }
  scope.store.save();
  return null;
}

/// The avatar at the top right of every tab; opens Settings (DESIGN-09).
/// Shows the learner's initial once a name is set.
/// Light / dark switch beside the profile button (DESIGN-22): a moon on
/// the light palette, a sun on the dark one. Same setting as the
/// Settings "Görünüm" row.
class AppearanceButton extends StatelessWidget {
  const AppearanceButton({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final dark = store.darkMode;
    return Semantics(
      button: true,
      toggled: dark,
      label: tr('Koyu görünüm', 'Dark appearance'),
      excludeSemantics: true,
      child: InkWell(
        key: const Key('toggle_appearance'),
        customBorder: const CircleBorder(),
        onTap: () {
          tapHaptic(context);
          store
            ..darkMode = !dark
            ..save();
        },
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: TC.card,
                shape: BoxShape.circle,
                border: Border.all(color: TC.line),
              ),
              child: Icon(dark ? Ic.sun : Ic.moon, color: TC.ink, size: 19),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  static String? _initial(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TrainerScope>();
    final name = scope?.store.username.trim() ?? '';
    if (name.isEmpty) return null;
    return trCaps(name.characters.first);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tr('Ayarlar', 'Settings'),
    excludeSemantics: true,
    child: InkWell(
      key: const Key('open_settings'),
      customBorder: const CircleBorder(),
      onTap: () {
        tapHaptic(context);
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
      },
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                // The hero's blue on a gold ring: the initial reads white on
                // it (the old near-white fill hid a white letter).
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [TC.heroTo, TC.heroFrom],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: TC.sun, width: 1.5),
                ),
                child: _initial(context) != null
                    ? Text(
                        _initial(context)!,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: TC.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : Icon(Ic.userRound, color: TC.ink, size: 20),
              ),
              Positioned(
                right: 0,
                bottom: 1,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: TC.teal,
                    shape: BoxShape.circle,
                    border: Border.all(color: TC.canvas, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Settings as a page of its own, reached from [ProfileButton].
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(backgroundColor: TC.canvas, body: SettingsTab(pushed: true));
}

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, this.pushed = false});

  /// Opened as a page: a back arrow above the header.
  final bool pushed;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return SafeArea(
      bottom: pushed,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (pushed)
            CrumbBar(
              crumb: trCaps(tr('Profil', 'Profile')),
              onBack: () => Navigator.of(context).pop(),
            ),
          tabHeader(
            tr('Senin düzenin', 'Your setup'),
            tr('Ayarlar', 'Settings'),
            '',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: TC.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Ic.userRound, color: TC.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // The learner's own name, as Today greets
                            // them; the app name only when none was given.
                            Text(
                              store.username.trim().isEmpty
                                  ? tr('Profilin', 'Your profile')
                                  : store.username.trim(),
                              key: const Key('profile_name'),
                              style: TT.title,
                            ),
                            if (store.part != null)
                              Text(
                                tr(
                                  'Çalışma aralığı: ${store.part!.title}',
                                  'Practice range: ${store.part!.title}',
                                ),
                                style: TT.small,
                              ),
                            Text(
                              tr(
                                'İlerlemen yalnız bu cihazda saklanıyor',
                                'Your progress is kept only on this device',
                              ),
                              style: TT.small,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // The voice/choir switch moved here from the top of Today.
                if (ChoirScope.maybeOf(context) != null) ...[
                  _Caption(tr('UYGULAMA MODU', 'APP MODE')),
                  _ModeSwitch(store: store, pushed: pushed),
                ],
                _Caption(tr('SES', 'VOICE')),
                _Group([
                  _Item(
                    key: const Key('settings_mic_check'),
                    icon: Ic.mic,
                    title: tr('Mikrofon testi', 'Microphone check'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<MicCheckStatus?>(
                        builder: (_) => const MicCheckScreen(),
                      ),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_part'),
                    icon: Ic.mic,
                    title: tr('Çalışma aralığım', 'My practice range'),
                    value: store.part?.title ?? tr('Seçilmedi', 'Not chosen'),
                    onTap: () => showVoicePartSheet(context),
                  ),
                  _Item(
                    icon: Ic.audioLines,
                    title: tr('Ses aralığım', 'My vocal range'),
                    value:
                        _rangeLabel(store) ?? tr('Ölçülmedi', 'Not measured'),
                  ),
                ]),
                _Caption(tr('TERCİHLER', 'PREFERENCES')),
                _Group([
                  // WIDE-01: the goal and minutes picked in onboarding stay
                  // editable; changing them re-plans today's route only.
                  _Item(
                    key: const Key('settings_goal'),
                    icon: Ic.target,
                    title: tr('Çalışma hedefi', 'Practice goal'),
                    value: _goalsLabel(store),
                    onTap: () => _pickGoals(context, store),
                  ),
                  // PLACE-01: the stated level and a re-runnable placement
                  // on the track's current path. Progress is never removed.
                  _Item(
                    key: const Key('settings_level'),
                    icon: Ic.signal,
                    title: tr('Seviye', 'Level'),
                    value:
                        ExperienceLevelInfo.fromId(
                          store.answers['level'],
                        )?.title ??
                        tr('Seçilmedi', 'Not chosen'),
                    onTap: () => _pick<ExperienceLevel?>(
                      context,
                      tr('Seviye', 'Level'),
                      ExperienceLevel.values,
                      ExperienceLevelInfo.fromId(store.answers['level']),
                      (l) => l!.title,
                      (l) => store
                        ..answers['level'] = l!.id
                        ..save(),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_placement'),
                    icon: Ic.target,
                    title: tr('Seviyemi bul', 'Find my level'),
                    subtitle: tr(
                      '${focusTrainer(store).title} · kısa ve yaklaşık',
                      '${focusTrainer(store).title} · short and approximate',
                    ),
                    onTap: () => beginPlacement(
                      store,
                      Navigator.of(context),
                      trainer: focusTrainer(store),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_minutes'),
                    icon: Ic.timer,
                    title: tr('Günlük süre', 'Daily time'),
                    value: tr(
                      '${store.dailyMinutes} dk',
                      '${store.dailyMinutes} min',
                    ),
                    onTap: () => _pick<int>(
                      context,
                      tr('Günlük süre', 'Daily time'),
                      dailyMinuteChoices,
                      store.dailyMinutes,
                      (m) => tr('$m dk', '$m min'),
                      (m) => store
                        ..dailyMinutes = m
                        ..save(),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_xp_goal'),
                    icon: Ic.target,
                    title: tr('Günlük XP hedefi', 'Daily XP goal'),
                    value: '${store.dailyXpGoal} XP',
                    onTap: () => _pick<int>(
                      context,
                      tr('Günlük XP hedefi', 'Daily XP goal'),
                      dailyXpGoalChoices,
                      store.dailyXpGoal,
                      (g) => '$g XP',
                      (g) => store
                        ..dailyXpGoalOverride = g
                        ..save(),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_pass_percent'),
                    icon: Ic.percent,
                    title: tr('Başarı ölçüsü', 'Success bar'),
                    value: '%${store.passPercent}',
                    onTap: () => _pick<int>(
                      context,
                      tr(
                        'Başarı ölçüsü · egzersizlerde doğru oranı',
                        'Success bar · share right in exercises',
                      ),
                      passPercentChoices,
                      store.passPercent,
                      (p) => p == 100
                          ? tr('%100 · hepsi doğru', '100% · all right')
                          : '%$p',
                      (p) => store
                        ..passPercent = p
                        ..save(),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_appearance'),
                    icon: store.darkMode ? Ic.moon : Ic.sun,
                    title: tr('Görünüm', 'Appearance'),
                    value: store.darkMode
                        ? tr('Koyu', 'Dark')
                        : tr('Açık', 'Light'),
                    onTap: () => _pick<bool>(
                      context,
                      tr('Görünüm', 'Appearance'),
                      const [false, true],
                      store.darkMode,
                      (d) => d ? tr('Koyu', 'Dark') : tr('Açık', 'Light'),
                      (d) => store
                        ..darkMode = d
                        ..save(),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_language'),
                    icon: Ic.languages,
                    title: tr('Dil', 'Language'),
                    value: store.language == null
                        ? tr('Cihaz dili', 'Device language')
                        : languageName(store.language!),
                    onTap: () => _pick<String>(
                      context,
                      tr('Dil', 'Language'),
                      ['device', ...Lang.supported],
                      store.language ?? 'device',
                      (l) => l == 'device'
                          ? tr('Cihaz dili', 'Device language')
                          : languageName(l),
                      (l) => store
                        ..language = l == 'device' ? null : l
                        ..save(),
                    ),
                  ),
                  _Item(
                    icon: Ic.music2,
                    title: tr('Nota gösterimi', 'Note names'),
                    value: store.notation == NoteNotation.solfege
                        ? tr('Solfej (Do Re Mi)', 'Solfège (Do Re Mi)')
                        : tr('Harf (C D E)', 'Letters (C D E)'),
                    onTap: () => _pick<NoteNotation>(
                      context,
                      tr('Nota gösterimi', 'Note names'),
                      NoteNotation.values,
                      store.notation,
                      (n) => n == NoteNotation.solfege
                          ? tr('Do Re Mi (solfej)', 'Do Re Mi (solfège)')
                          : tr('C D E (harf)', 'C D E (letters)'),
                      (n) => store
                        ..notation = n
                        ..save(),
                    ),
                  ),
                  _Item(
                    icon: Ic.arrowLeftRight,
                    title: tr('Transpozisyon', 'Transposition'),
                    subtitle: tr('Yalnız pratik modu', 'Practice mode only'),
                    value: PitchClass.name(store.transposition, store.notation),
                    onTap: () => _pick<int>(
                      context,
                      tr(
                        'Hangi notayı Do duyacaksın?',
                        'Which note should sound as ${PitchClass.name(0, store.notation)}?',
                      ),
                      List.generate(12, (i) => i),
                      store.transposition,
                      (i) => PitchClass.name(i, store.notation),
                      (i) => store
                        ..transposition = i
                        ..save(),
                    ),
                  ),
                  _Item(
                    icon: Ic.volume2,
                    title: tr('Ses', 'Sound'),
                    value: store.timbre.label,
                    onTap: () => _pick<Timbre>(
                      context,
                      tr('Enstrüman sesi', 'Instrument sound'),
                      Timbre.values,
                      store.timbre,
                      (t) => t.label,
                      (t) {
                        store
                          ..timbre = t
                          ..save();
                        TrainerScope.of(context).audio.timbre = t;
                      },
                    ),
                  ),
                  _Toggle(
                    key: const Key('ui_sounds_toggle'),
                    icon: Ic.music2,
                    title: tr('Arayüz sesleri', 'Interface sounds'),
                    value: store.uiSounds,
                    onChanged: (v) => store
                      ..uiSounds = v
                      ..save(),
                  ),
                  _Toggle(
                    key: const Key('mascot_toggle'),
                    icon: Ic.sparkles,
                    title: tr('Maskotu göster', 'Show mascot'),
                    value: store.showMascot,
                    onChanged: (v) => store
                      ..showMascot = v
                      ..save(),
                  ),
                  if (store.showMascot)
                    _Item(
                      key: const Key('settings_mascot_pick'),
                      icon: Ic.smile,
                      title: tr('Maskot karakteri', 'Mascot character'),
                      value: () {
                        final c = resolveMascot(
                          store.mascotId,
                          store.ownedMascots,
                        );
                        return tr(c.nameTr, c.nameEn);
                      }(),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MascotPickerScreen(),
                        ),
                      ),
                    ),
                  _Toggle(
                    icon: Ic.keyboard,
                    title: tr('Klavye', 'Keyboard'),
                    subtitle: tr('Yalnız nota eğitimi', 'Note training only'),
                    value: store.keyboard,
                    onChanged: (v) => store
                      ..keyboard = v
                      ..save(),
                  ),
                  _Toggle(
                    icon: Ic.lightbulb,
                    title: tr('Cevap ipuçları', 'Answer hints'),
                    value: store.hints,
                    onChanged: (v) => store
                      ..hints = v
                      ..save(),
                  ),
                  _Toggle(
                    key: const Key('notifications_toggle'),
                    icon: Ic.bell,
                    title: tr('Bildirimler', 'Notifications'),
                    subtitle: tr(
                      'Her akşam 19:00 hatırlatma',
                      'A reminder at 19:00 each evening',
                    ),
                    value: store.notifications,
                    onChanged: (v) async {
                      final messenger = ScaffoldMessenger.of(context);
                      final error = await setReminder(context, v);
                      if (error != null) {
                        messenger.showSnackBar(SnackBar(content: Text(error)));
                      }
                    },
                  ),
                ]),
                _Caption(tr('ÜYELİK', 'MEMBERSHIP')),
                _Group([
                  _Item(
                    key: const Key('settings_choir'),
                    icon: Ic.users,
                    title: tr('Koro modülü', 'Choir module'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ChoirTab(asTab: false),
                      ),
                    ),
                  ),
                  _Item(
                    key: const Key('settings_membership'),
                    icon: Ic.gem,
                    title: tr('Premium ve Plus', 'Premium and Plus'),
                    value: tr('Yakında', 'Soon'),
                    onTap: () => openMembership(context, source: 'settings'),
                  ),
                ]),
                _Caption(tr('HAKKINDA', 'ABOUT')),
                _Group([
                  _Item(
                    icon: Ic.circleHelp,
                    title: tr('Nasıl çalışır?', 'How does it work?'),
                    onTap: () => _info(
                      context,
                      tr('Nasıl çalışır?', 'How does it work?'),
                      tr(
                        'Her eğitmenin bir Öğren yolu (dersler, kontrol noktaları, final) ve bir Pratik modu vardır. '
                            'Dersler yeni sesi tanıtır, hızlı kontrolle pekiştirir, sonra pratikte ölçer. '
                            'Sesler cihazda sentezlenir. Ses Atölyesi mikrofonla ses aralığı ve tekrar çalışmaları sunar; '
                            'bu ölçümler deneyseldir ve eğitimci değerlendirmesinin yerini tutmaz.',
                        'Each trainer has a Learn path (lessons, checkpoints, a final) and a Practice mode. '
                            'Lessons introduce a new sound, reinforce it with a quick check, then measure it in practice. '
                            'Sounds are synthesised on the device. The Voice Lab offers range and repeat exercises with the microphone; '
                            'these measurements are experimental and do not replace an educator\'s assessment.',
                      ),
                    ),
                  ),
                  _Item(
                    icon: Ic.shield,
                    title: tr('Gizlilik', 'Privacy'),
                    onTap: () => _info(
                      context,
                      tr('Gizlilik', 'Privacy'),
                      tr(
                        'Cevapların, ilerlemen ve tercihlerin yalnız bu cihazda saklanır. Hesap, reklam ya da izleme yoktur. '
                            'Mikrofon yalnız kaydı sen başlattığında kullanılır; kayıtlar yüklenmez. '
                            'Derslerdeki son denemen, dinleyebilmen için cihazda geçici olarak tutulur ve dersten çıkınca silinir; uygulama beklenmedik kapanırsa bir sonraki açılışta silinir. '
                            'Koro kayıtların yalnız sen paylaşırsan şefe gider.',
                        'Your answers, progress and preferences are kept only on this device. There is no account, advertising or tracking. '
                            'The microphone is used only when you start a recording; recordings are not uploaded. '
                            'Your last lesson take is kept temporarily on this device so you can listen back, and is deleted when you leave the lesson; if the app closes unexpectedly, it is deleted at the next start. '
                            'Your choir takes reach the conductor only if you share them.',
                      ),
                    ),
                  ),
                  if (TrainerScope.of(context).research case final research?)
                    ListenableBuilder(
                      listenable: research,
                      builder: (context, _) => _Item(
                        key: const Key('research_log'),
                        icon: Ic.chartLine,
                        title: tr('Araştırma ölçümü', 'Research log'),
                        value: research.consent
                            ? tr('Açık', 'On')
                            : tr('Kapalı', 'Off'),
                        onTap: () => _researchSheet(context, research),
                      ),
                    ),
                  if (TrainerScope.of(context).reviewPilot case final log?
                      when store.canOfferReviewPilotObservation)
                    _Item(
                      key: const Key('review_pilot_settings'),
                      icon: Ic.chartLine,
                      title: tr('Tekrar kartı pilotu', 'Review-card pilot'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReviewPilotScreen(
                            log: log,
                            clock: () => store.now,
                          ),
                        ),
                      ),
                    ),
                  _Item(
                    icon: Ic.fileMusic,
                    title: tr('Kullanım koşulları', 'Terms of use'),
                    onTap: () => _info(
                      context,
                      tr('Kullanım koşulları', 'Terms of use'),
                      tr(
                        'Vocalart beta sürümündedir. İçerik taslaktır, eğitimci onayından geçmemiştir ve sınav başarısı garantisi vermez.',
                        'Vocalart is in beta. The content is a draft, has not been approved by educators and does not guarantee exam success.',
                      ),
                    ),
                  ),
                  _Item(
                    icon: Ic.heart,
                    title: tr('Teşekkürler', 'Thanks'),
                    onTap: () => _info(
                      context,
                      tr('Teşekkürler', 'Thanks'),
                      tr(
                        'Flutter, just_audio, record ve açık kaynak topluluğuna. Piyano notaları Vocalart için kaydedildi; akorlar ve diğer enstrümanlar uygulama içinde sentezlenir. Üçüncü taraf lisanslı kayıt kullanılmaz.',
                        'To Flutter, just_audio, record and the open source community. Piano notes were recorded for Vocalart; chords and the other instruments are synthesised in the app. No third-party licensed recordings are used.',
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                _Group([
                  _Item(
                    icon: Ic.logOut,
                    title: tr('Baştan başla', 'Start over'),
                    subtitle: tr(
                      'Tanıtımı yeniden göster, ilerlemeyi sıfırla',
                      'Show the introduction again, reset progress',
                    ),
                    onTap: () => _reset(context),
                  ),
                  _Item(
                    key: const Key('delete_data'),
                    icon: Ic.trash2,
                    iconColor: TC.red,
                    title: tr('Verilerimi sil', 'Delete my data'),
                    onTap: () => _reset(context),
                  ),
                ]),
                const SizedBox(height: 16),
                Text(
                  appVersionLabel,
                  textAlign: TextAlign.center,
                  style: TT.small,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _reset(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: tr('Tüm veriler silinsin mi?', 'Delete all data?'),
      message: tr(
        'Bu cihazdaki ilerleme, sonuçlar, tercihler, hatırlatma ve koro '
            'kayıtları silinir. Geri alınamaz.',
        'Progress, results, preferences, the reminder and choir takes on '
            'this device are deleted. This cannot be undone.',
      ),
      cancel: tr('Vazgeç', 'Cancel'),
      confirm: tr('Sil', 'Delete'),
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final deleted = await _wipe(
      TrainerScope.read(context),
      ChoirScope.maybeOf(context)?.store,
    );
    // The app is back at onboarding underneath; leave this page too.
    if (deleted) {
      nav.popUntil((r) => r.isFirst);
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          tr(
            'Veriler silinemedi. Bir kısmı silinmiş olabilir, tekrar dene.',
            'The data could not be deleted. Some of it may be gone; try again.',
          ),
        ),
      ),
    );
  }

  /// The trainer store goes last: emptying it leaves this screen, so a failure
  /// stays visible here. Every step is safe to repeat on retry.
  static Future<bool> _wipe(TrainerScope scope, ChoirStore? choir) async {
    try {
      final reminder = await scope.reminders?.wipe();
      if (reminder == ReminderUpdateOutcome.failed ||
          reminder == ReminderUpdateOutcome.busy) {
        return false;
      }
      await scope.history?.clear();
      await scope.research?.clear();
      await choir?.clearAll();
      final temp = await scope.purgeTempAudio?.call();
      if (temp != null && !temp.clean) return false;
      await scope.store.resetAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The research log is off until the person turns it on here.
  static void _researchSheet(BuildContext context, ResearchLog research) =>
      showTrainerSheet<void>(
        context,
        (context) => ListenableBuilder(
          listenable: research,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr('Araştırma ölçümü', 'Research log'),
                textAlign: TextAlign.center,
                style: TT.h3,
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  'Açarsan uygulama, günün hangi adımlarını bitirdiğini '
                      '(nefes, tekrar, ders, yankı, ses) dakikasıyla bu '
                      'cihazda tutar ve rastgele bir araştırma kodu '
                      'oluşturur. Ses, ad, cevap ya da yazdığın metin '
                      'tutulmaz. Hiçbir şey gönderilmez; paylaşmak ayrıca '
                      'sorulur. Kapatınca kayıt ve kod silinir.',
                  'If you turn it on, the app keeps on this device which '
                      'steps of the day you finished (breath, review, lesson, '
                      'echo, voice), to the minute, and makes a random '
                      'research code. No audio, name, answer or text you '
                      'typed is kept. Nothing is sent; sharing would be '
                      'asked separately. Turning it off deletes the log and '
                      'the code.',
                ),
                style: TT.body,
              ),
              const SizedBox(height: 10),
              Text(
                research.consent
                    ? tr(
                        'Açık · ${research.events.length} kayıt bu cihazda',
                        'On · ${research.events.length} entries on this device',
                      )
                    : tr('Kapalı', 'Off'),
                key: const Key('research_state'),
                textAlign: TextAlign.center,
                style: TT.small,
              ),
              const SizedBox(height: 16),
              BigButton(
                key: const Key('research_toggle'),
                label: research.consent
                    ? tr('Kapat ve sil', 'Turn off and delete')
                    : tr('Aç', 'Turn on'),
                onPressed: () => research.setConsent(!research.consent),
              ),
            ],
          ),
        ),
      );

  static void _info(BuildContext context, String title, String body) =>
      showTrainerSheet<void>(
        context,
        (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, textAlign: TextAlign.center, style: TT.h3),
            const SizedBox(height: 10),
            Text(body, style: TT.body),
            const SizedBox(height: 16),
            BigButton(
              label: tr('Tamam', 'OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );

  /// "Main goal" alone, or "Main goal +2" when more are chosen.
  static String _goalsLabel(TrainerStore store) {
    final goals = goalsFrom(store.answers);
    if (goals.isEmpty) return tr('Seçilmedi', 'Not chosen');
    return goals.length == 1
        ? goals.first.title
        : '${goals.first.title} +${goals.length - 1}';
  }

  /// Several goals, in order (GOAL-MULTI-01): a tap adds one at the end or
  /// takes it out; the first is the main goal. At least one stays chosen.
  static void _pickGoals(BuildContext context, TrainerStore store) =>
      showTrainerSheet<void>(
        context,
        (context) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              final goals = goalsFrom(store.answers);
              return ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    tr('Çalışma hedefi', 'Practice goal'),
                    textAlign: TextAlign.center,
                    style: TT.h3,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Birden fazla seçebilirsin. İlk seçtiğin ana hedeftir; '
                          'günlerin çoğu ona ayrılır.',
                      'You can pick more than one. The first you pick is '
                          'your main goal and gets most of your days.',
                    ),
                    textAlign: TextAlign.center,
                    style: TT.small,
                  ),
                  const SizedBox(height: 12),
                  for (final g in practiceGoalChoices)
                    ChoiceTile(
                      key: Key('settings_goal_${g.id}'),
                      label: switch (goals.indexOf(g)) {
                        -1 => g.title,
                        0 => '${g.title} · ${tr('ana hedef', 'main goal')}',
                        final i => '${g.title} · ${i + 1}',
                      },
                      selected: goals.contains(g),
                      multi: true,
                      color: TC.primary,
                      onTap: () {
                        final next = [...goals];
                        if (!next.remove(g)) next.add(g);
                        if (next.isEmpty) return;
                        writeGoals(store.answers, next, day: dayKey(store.now));
                        store.save();
                        setState(() {});
                      },
                    ),
                  const SizedBox(height: 8),
                  SoftButton(
                    key: const Key('settings_goal_done'),
                    label: tr('Tamam', 'Done'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              );
            },
          ),
        ),
      );

  static void _pick<T>(
    BuildContext context,
    String title,
    List<T> values,
    T current,
    String Function(T) label,
    ValueChanged<T> onPick,
  ) => showTrainerSheet<void>(
    context,
    (context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text(title, textAlign: TextAlign.center, style: TT.h3),
          const SizedBox(height: 12),
          for (final v in values)
            ChoiceTile(
              label: label(v),
              selected: v == current,
              multi: false,
              color: TC.primary,
              onTap: () {
                onPick(v);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
    child: Text(text, style: TT.caps),
  );
}

class _Group extends StatelessWidget {
  const _Group(this.children);
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, indent: 60, color: TC.line),
          children[i],
        ],
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this._iconColor,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final Color? _iconColor;
  Color get iconColor => _iconColor ?? TC.body;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor == TC.red ? TC.coralSoft : TC.line,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TT.title),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 12, color: TC.muted),
                  ),
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 8),
            // A long value wraps, not overflows. Width-capped rather than
            // flexible: a loose flex child reserves half the row even when
            // its text is short, which squeezed the title and left the arrow
            // floating short of the right edge.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: TextStyle(color: TC.body, fontSize: 13.5),
              ),
            ),
          ],
          const SizedBox(width: 4),
          // Figma 31-33: the arrow sits in a small lavender tile.
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: TC.primarySoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Ic.chevronRight, color: TC.primary, size: 16),
          ),
        ],
      ),
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  // The whole row is the target: the bare switch is under 44 points tall and
  // a screen reader would announce it without its title.
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: TC.line,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: TC.body),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TT.title),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 12, color: TC.muted),
                    ),
                ],
              ),
            ),
            CupertinoSwitch(
              value: value,
              activeTrackColor: TC.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    ),
  );
}

/// "Ses eğitimi / Koro": which app the learner is in. Switching from the
/// pushed Settings page goes straight back to the switched home.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.store, required this.pushed});
  final TrainerStore store;
  final bool pushed;

  @override
  Widget build(BuildContext context) {
    Widget segment(String mode, String label, IconData icon) {
      final on = (mode == 'choir') == (store.appMode == 'choir');
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: Material(
            color: on ? TC.sun : TC.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: on ? TC.sun : TC.line),
            ),
            child: InkWell(
              key: Key('mode_$mode'),
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                tapHaptic(context);
                if (store.appMode != mode) {
                  store.appMode = mode;
                  store.save();
                }
                if (pushed) Navigator.of(context).maybePop();
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 18, color: on ? TC.onSun : TC.muted),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: on ? TC.onSun : TC.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      key: const Key('settings_mode'),
      children: [
        segment('voice', tr('Ses eğitimi', 'Voice training'), Ic.mic),
        const SizedBox(width: 10),
        segment('choir', tr('Koro', 'Choir'), Ic.users),
      ],
    );
  }
}
