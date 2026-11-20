import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/account_consent_controller.dart';
import '../../domain/account_consent.dart';
import '../../domain/lang.dart';
import '../../trainer/ui/kit.dart';
import '../app/choir_scope.dart';
import 'online_choir_controller.dart';

/// Account age and parent confirmation screens (CONSENT-01). Only an
/// account is affected: practice without one stays free and untouched.

String _consentError(Object error) => error is ConsentException
    ? consentErrorText(
        error.code,
        tr,
        retryAfterSeconds: error.retryAfterSeconds,
      )
    : consentErrorText('unknown', tr);

/// Asks for a birth year (no full date). Used before the e-mail code and,
/// for accounts without one, after sign-in.
class BirthYearPage extends StatefulWidget {
  const BirthYearPage({super.key, required this.onChosen, this.busy = false});

  /// Called with the chosen year; the page shows a spinner meanwhile.
  final Future<void> Function(int year) onChosen;
  final bool busy;

  @override
  State<BirthYearPage> createState() => _BirthYearPageState();
}

class _BirthYearPageState extends State<BirthYearPage> {
  int? _year;
  var _busy = false;

  Future<void> _go() async {
    final year = _year;
    if (year == null) return;
    setState(() => _busy = true);
    try {
      await widget.onChosen(year);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final thisYear = DateTime.now().toUtc().year;
    return ChoirPage(
      title: tr('Doğum yılın', 'Your birth year'),
      crumb: tr('Hesap', 'Account'),
      subtitle: tr(
        'Yalnız yılı soruyoruz. 18 yaşından küçüksen koro ve Premium için '
            'velinin onayı gerekir.',
        'We only ask for the year. If you are under 18, a parent confirms '
            'before choirs and Premium.',
      ),
      bottom: BigButton(
        key: const Key('birth_year_continue'),
        label: tr('Devam', 'Continue'),
        busy: _busy || widget.busy,
        onPressed: _year == null || _busy ? null : _go,
      ),
      children: [
        AppCard(
          padding: const EdgeInsets.all(10),
          child: SizedBox(
            height: 300,
            // Newest years first: a teenager finds theirs without
            // scrolling through a century.
            child: GridView.count(
              key: const Key('birth_year_picker'),
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.6,
              children: [
                for (var y = thisYear - 5; y >= thisYear - 100; y--)
                  OptionChip(
                    key: Key('birth_year_$y'),
                    label: '$y',
                    selected: _year == y,
                    onTap: () => setState(() => _year = y),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Under 13: no account. Kind, final, and without a "change year" button
/// on the spot; practice stays open.
class UnderAgePage extends StatelessWidget {
  const UnderAgePage({super.key});

  @override
  Widget build(BuildContext context) => ChoirPage(
    key: const Key('under_age_block'),
    title: tr('Hesap 13 yaş ve üzeri için', 'Accounts are for 13 and up'),
    crumb: tr('Hesap', 'Account'),
    bottom: BigButton(
      key: const Key('under_age_back'),
      label: tr('Pratiğe dön', 'Back to practice'),
      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
    ),
    children: [
      AppCard(
        child: Text(
          tr(
            'Vocalart hesabı 13 yaş ve üzeri içindir; hesapsız pratik serbest. '
                'Kulak, ritim, ses ve nefes çalışmalarının hepsi hesap olmadan '
                'bu cihazda açık kalır.',
            'A Vocalart account is for ages 13 and up; practice without an '
                'account is free. Ear, rhythm, voice and breath work all stay '
                'open on this device without one.',
          ),
          style: TT.body.copyWith(color: TC.ink),
        ),
      ),
    ],
  );
}

/// A signed-in account without a birth year (made before CONSENT-01, or on
/// another device) declares it here.
class BirthYearScreen extends StatefulWidget {
  const BirthYearScreen({super.key});
  @override
  State<BirthYearScreen> createState() => _BirthYearScreenState();
}

class _BirthYearScreenState extends State<BirthYearScreen> {
  Future<void> _declare(int year) async {
    final consent = AccountConsentScope.read(context)!;
    final online = OnlineChoirScope.maybeOf(context);
    final nav = Navigator.of(context);
    try {
      await consent.declareBirthYear(year);
    } on ConsentException catch (e) {
      if (e.code == 'under_minimum_age') {
        // No account under 13: sign out and show the block. Deleting the
        // account stays an explicit user action (Settings), so a mis-tapped
        // year can never wipe a choir and its data.
        await _signOut(online);
        return;
      }
      if (mounted) toast(context, _consentError(e));
      return;
    }
    if (!mounted) return;
    if (consent.gate == ConsentGate.needsParent) {
      nav.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const ParentConsentScreen()),
      );
    } else {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final consent = AccountConsentScope.maybeOf(context);
    if (consent == null || consent.underAgeBlocked) return const UnderAgePage();
    return BirthYearPage(onChosen: _declare);
  }
}

Future<void> _signOut(OnlineChoirController? online) async {
  if (online == null) return;
  try {
    await online.signOut();
  } catch (_) {}
}

/// Explains what the parent receives, takes their address, then shows the
/// pending state with resend (cooldown) and a status refresh.
class ParentConsentScreen extends StatefulWidget {
  const ParentConsentScreen({super.key});
  @override
  State<ParentConsentScreen> createState() => _ParentConsentScreenState();
}

class _ParentConsentScreenState extends State<ParentConsentScreen> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  var _busy = false;
  var _refreshing = false;
  var _editing = false;
  String? _error;
  Timer? _tick;

  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Repaints the resend countdown once a second while it runs.
  void _countDown(int wait) {
    if (wait <= 0 || _tick != null) return;
    _tick = Timer(const Duration(seconds: 1), () {
      _tick = null;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _send(AccountConsentController consent) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await consent.sendParentEmail(_email.text, name: _name.text);
      _editing = false;
    } catch (e) {
      _error = _consentError(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _refresh(AccountConsentController consent) async {
    setState(() {
      _refreshing = true;
      _error = null;
    });
    await consent.refresh();
    if (mounted) setState(() => _refreshing = false);
  }

  String _date(DateTime d) {
    final l = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(l.day)}.${two(l.month)}.${l.year} ${two(l.hour)}:${two(l.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final consent = AccountConsentScope.maybeOf(context);
    if (consent == null) return const SizedBox.shrink();
    final c = consent.consent;
    final confirmed = consent.gate == ConsentGate.allowed;
    final revoked = c?.status == ConsentStatus.revoked;
    final live = c != null && c.linkLive(consent.now.toUtc());
    final expired =
        c != null &&
        c.status == ConsentStatus.pending &&
        c.parentEmailMasked != null &&
        !live;
    final showForm = !confirmed && !revoked && (!live || _editing);
    final wait = consent.resendWaitSeconds;
    _countDown(wait);

    final Widget bottom;
    final List<Widget> body;
    if (confirmed) {
      bottom = BigButton(
        key: const Key('consent_done'),
        label: tr('Tamam', 'Done'),
        onPressed: () => Navigator.of(context).maybePop(),
      );
      body = [
        AppCard(
          key: const Key('consent_confirmed'),
          child: Text(
            tr(
              'Velin onayladı. Koroya katılabilir, koro kurabilir ve Premium '
                  'alabilirsin.',
              'Your parent confirmed. You can join or set up a choir and get '
                  'Premium.',
            ),
            style: TT.title,
          ),
        ),
      ];
    } else if (revoked) {
      bottom = BigButton(
        label: tr('Durumu yenile', 'Refresh status'),
        busy: _refreshing,
        onPressed: _refreshing ? null : () => _refresh(consent),
      );
      body = [
        AppCard(
          key: const Key('consent_revoked'),
          child: Text(consentErrorText('consent_revoked', tr), style: TT.body),
        ),
      ];
    } else if (showForm) {
      final valid = _emailShape.hasMatch(_email.text.trim());
      bottom = BigButton(
        key: const Key('consent_send'),
        label: wait > 0
            ? tr('$wait sn sonra gönderebilirsin', 'Send again in $wait s')
            : tr('Onay bağlantısını gönder', 'Send the confirmation link'),
        busy: _busy,
        onPressed: valid && !_busy && wait == 0 ? () => _send(consent) : null,
      );
      body = [
        AppCard(
          child: Text(
            tr(
              'Velinin e-postasına kısa bir mesaj gidecek: senin bir Vocalart '
                  'hesabı açtığını, koro ve Premium için onayının istendiğini '
                  'anlatır ve bir "Onaylıyorum" bağlantısı içerir. Bağlantı 7 '
                  'gün geçerli. Adresin tamamı saklanmaz.',
              'Your parent gets a short e-mail: it says you opened a Vocalart '
                  'account, asks them to confirm for choirs and Premium, and '
                  'has an "I confirm" link. The link works for 7 days. The full '
                  'address is not stored.',
            ),
            style: TT.body.copyWith(color: TC.ink),
          ),
        ),
        if (expired)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              tr(
                'Önceki bağlantının süresi doldu. Yeniden gönderebilirsin.',
                'The previous link expired. You can send a new one.',
              ),
              key: const Key('consent_expired'),
              style: TT.body,
            ),
          ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('consent_parent_email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          onChanged: (_) => setState(() {}),
          decoration: choirField(tr('Velinin e-postası', 'Parent\'s e-mail')),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('consent_parent_name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: choirField(
            tr('Velinin adı (isteğe bağlı)', 'Parent\'s name (optional)'),
          ),
        ),
      ];
    } else {
      bottom = BigButton(
        key: const Key('consent_refresh'),
        label: tr('Durumu yenile', 'Refresh status'),
        busy: _refreshing,
        onPressed: _refreshing ? null : () => _refresh(consent),
      );
      body = [
        AppCard(
          key: const Key('consent_pending'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tag(
                tr('ONAY BEKLENİYOR', 'WAITING FOR CONFIRMATION'),
                color: TC.primary,
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'Onay bağlantısı ${c!.parentEmailMasked} adresine gitti.',
                  'The confirmation link went to ${c.parentEmailMasked}.',
                ),
                style: TT.title,
              ),
              const SizedBox(height: 6),
              Text(
                tr(
                  'Bağlantı ${_date(c.expiresAt!)} tarihine kadar geçerli. '
                      'Velin onaylayınca "Durumu yenile"ye dokun.',
                  'The link works until ${_date(c.expiresAt!)}. When your '
                      'parent has confirmed, tap "Refresh status".',
                ),
                style: TT.body,
              ),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextLink(
              wait > 0
                  ? tr('$wait sn sonra yeniden gönder', 'Resend in $wait s')
                  : tr('Yeniden gönder', 'Resend'),
              key: const Key('consent_resend'),
              onTap: () {
                if (wait == 0 && !_busy) setState(() => _editing = true);
              },
            ),
          ],
        ),
      ];
    }

    return ChoirPage(
      title: tr('Veli onayı', 'Parent confirmation'),
      crumb: tr('Hesap', 'Account'),
      subtitle: confirmed
          ? null
          : tr(
              '18 yaşından küçüksen koro ve Premium için velinin bir kez '
                  'onaylaması gerekiyor. Hesapsız pratik her zaman serbest.',
              'If you are under 18, a parent confirms once before choirs and '
                  'Premium. Practice without an account is always free.',
            ),
      bottom: bottom,
      children: [
        ...body,
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _error!,
              key: const Key('consent_error'),
              style: TT.body.copyWith(color: TC.ink),
            ),
          ),
      ],
    );
  }
}

/// True when the account may set up/join a choir or buy Premium now (or
/// the build has no consent state). Otherwise opens the step that is
/// missing and returns false.
bool consentAllows(BuildContext context) {
  final consent = AccountConsentScope.read(context);
  if (consent == null) return true;
  final Widget? page = switch (consent.gate) {
    ConsentGate.needsBirthYear => const BirthYearScreen(),
    ConsentGate.needsParent => const ParentConsentScreen(),
    _ => null,
  };
  if (page == null) return true;
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  return false;
}

/// A status card for screens with gated actions; empty when nothing waits.
class ConsentGateCard extends StatelessWidget {
  const ConsentGateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final consent = AccountConsentScope.maybeOf(context);
    final gate = consent?.gate;
    if (gate != ConsentGate.needsBirthYear && gate != ConsentGate.needsParent) {
      return const SizedBox.shrink();
    }
    final birthYear = gate == ConsentGate.needsBirthYear;
    final pending = consent!.consent?.parentEmailMasked != null;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        key: const Key('consent_gate'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              birthYear
                  ? tr(
                      'Koro ve Premium için önce doğum yılını gir.',
                      'Enter your birth year before choirs and Premium.',
                    )
                  : pending
                  ? tr(
                      'Velinin onayı bekleniyor. Onaylayınca koro ve Premium '
                          'açılır.',
                      'Waiting for your parent to confirm. Choirs and Premium '
                          'open once they do.',
                    )
                  : tr(
                      'Koro ve Premium için velinin onayı gerekiyor.',
                      'Choirs and Premium need your parent\'s confirmation.',
                    ),
              style: TT.body.copyWith(color: TC.ink),
            ),
            TextLink(
              birthYear
                  ? tr('Doğum yılını gir', 'Enter birth year')
                  : tr('Veli onayına git', 'Go to parent confirmation'),
              key: const Key('consent_gate_open'),
              onTap: () => consentAllows(context),
            ),
          ],
        ),
      ),
    );
  }
}
