import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../application/account_consent_controller.dart';
import '../../domain/account_consent.dart';
import '../../trainer/ui/kit.dart';
import '../app/choir_scope.dart';
import '../app/choir_text.dart';
import '../domain/choir.dart';
import 'choir_backend.dart';
import 'consent_screens.dart';
import 'online_choir_controller.dart';
import 'online_choir_screen.dart';
import 'online_join.dart';

/// Runs a server call; shows the refusal as a toast. True when it worked.
/// Never throws: every caller resets its busy state on the result.
Future<bool> runOnline(
  BuildContext context,
  Future<void> Function() call,
) async {
  final text = CT.of(context);
  try {
    await call();
    return true;
  } on ChoirBackendException catch (e) {
    if (e.problem == BackendProblem.consentRequired && context.mounted) {
      // The server knows better than the device: catch up so the screen
      // shows the consent step next time.
      AccountConsentScope.read(context)?.refresh();
    }
    if (context.mounted) toast(context, text.backendProblem(e.problem));
    return false;
  } catch (error, stack) {
    // Not a refusal the server model knows (a file error, a malformed
    // answer). It is reported as a defect, but the caller still gets its
    // "false" so no button is left spinning without a word.
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'online choir',
      ),
    );
    if (context.mounted) {
      toast(context, text.backendProblem(BackendProblem.unknown));
    }
    return false;
  }
}

/// Top of the Koro tab when the build has a server: sign-in, the person's
/// choirs, waiting requests, join and set-up.
class OnlineChoirSection extends StatelessWidget {
  const OnlineChoirSection({super.key});

  @override
  Widget build(BuildContext context) {
    final online = OnlineChoirScope.of(context);
    final text = CT.of(context);
    if (!online.signedIn) {
      // STRAT-03 Faz 1: the way in names the two jobs, joining with a code
      // or setting a choir up; both start by signing in.
      void signIn() => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SignInScreen()));
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(text.choirEntryTitle, style: TT.h3),
              const SizedBox(height: 6),
              Text(
                text.choirEntryBody,
                style: TT.body.copyWith(color: TC.muted),
              ),
              const SizedBox(height: 14),
              BigButton(
                key: const Key('online_sign_in'),
                label: text.haveInvite,
                icon: Ic.qrCode,
                onPressed: signIn,
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('online_sign_in_setup'),
                onPressed: signIn,
                icon: const Icon(Ic.plus, size: 18),
                label: Text(text.setUpChoir),
              ),
              const SizedBox(height: 8),
              Text(text.onlineBody, style: TT.small.copyWith(color: TC.muted)),
            ],
          ),
        ),
      );
    }
    void open(Widget page) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (online.problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AppCard(
              border: TC.peach,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text.backendProblem(online.problem!), style: TT.body),
                  TextLink(text.retry, onTap: online.refresh),
                ],
              ),
            ),
          ),
        const ConsentGateCard(),
        Caption(text.caps(text.myOnlineChoirs)),
        for (final c in online.choirs)
          ChoirRow(
            key: Key('online_choir_${c.id}'),
            icon: Ic.users,
            title: c.choir.name,
            subtitle: _role(text, c.me),
            onTap: () => open(OnlineChoirScreen(choirId: c.id)),
          ),
        for (final r in online.waiting)
          ChoirRow(
            key: Key('online_request_${r.id}'),
            icon: Ic.hourglass,
            title: r.choirName ?? '',
            subtitle: text.waitingApproval,
            trailing: TextButton(
              onPressed: () => runOnline(
                context,
                () => online.act((b) => b.cancelJoinRequest(r.id)),
              ),
              child: Text(text.cancelRequest),
            ),
          ),
        if (online.loading && online.choirs.isEmpty && online.waiting.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
        const SizedBox(height: 6),
        BigButton(
          key: const Key('online_join'),
          label: text.joinWithCode,
          icon: Ic.qrCode,
          onPressed: () {
            if (consentAllows(context)) open(const JoinChoirScreen());
          },
        ),
        TextLink(
          text.createOnline,
          onTap: () async {
            if (!consentAllows(context)) return;
            final id = await showTrainerSheet<String>(
              context,
              (_) => const _CreateOnlineSheet(),
            );
            if (id != null && context.mounted) {
              toast(context, text.created);
              open(OnlineChoirScreen(choirId: id));
            }
          },
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                text.signedInAs(online.backend.email ?? ''),
                style: TT.small.copyWith(color: TC.muted),
              ),
            ),
            TextButton(
              key: const Key('online_sign_out'),
              onPressed: () => runOnline(context, online.signOut),
              child: Text(text.signOut),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: const Key('online_delete_account'),
            style: TextButton.styleFrom(foregroundColor: TC.red),
            onPressed: () => _deleteAccount(context, online),
            child: Text(text.deleteAccount),
          ),
        ),
      ],
    );
  }
}

/// Asks once, then deletes the account; the screens fall back to sign-in.
Future<void> _deleteAccount(
  BuildContext context,
  OnlineChoirController online,
) async {
  final text = CT.of(context);
  final ok =
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(text.deleteAccount),
          content: Text(text.deleteAccountBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(text.cancel),
            ),
            TextButton(
              key: const Key('confirm_delete_account'),
              style: TextButton.styleFrom(foregroundColor: TC.red),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(text.deleteAccount),
            ),
          ],
        ),
      ) ??
      false;
  if (!ok || !context.mounted) return;
  final done = await runOnline(context, online.deleteAccount);
  if (done && context.mounted) toast(context, text.accountDeleted);
}

String _role(CT text, ChoirMember me) {
  if (me.isConductor) return text.conductorTag;
  final part = me.part == null ? text.noPart : text.partName(me.part!);
  return me.leadsPart ? '$part · ${text.sectionLeader}' : part;
}

class _CreateOnlineSheet extends StatefulWidget {
  const _CreateOnlineSheet();
  @override
  State<_CreateOnlineSheet> createState() => _CreateOnlineSheetState();
}

class _CreateOnlineSheetState extends State<_CreateOnlineSheet> {
  final _choir = TextEditingController();
  final _name = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _choir.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final online = OnlineChoirScope.read(context);
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    String? id;
    final ok = await runOnline(context, () async {
      id = await online.act((b) => b.createChoir(_choir.text, _name.text));
    });
    if (ok) {
      nav.pop(id);
    } else if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final ready = _choir.text.trim().isNotEmpty && _name.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text.createOnline, style: TT.h3),
          const SizedBox(height: 14),
          TextField(
            key: const Key('online_choir_name'),
            controller: _choir,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.choirName),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('online_my_name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (ready && !_busy) _create();
            },
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.yourName),
          ),
          const SizedBox(height: 16),
          BigButton(
            key: const Key('online_create_confirm'),
            label: text.create,
            busy: _busy,
            onPressed: ready && !_busy ? _create : null,
          ),
        ],
      ),
    );
  }
}

/// How [SignInScreen] signs in.
enum SignInMethod { email, apple, google }

/// Email → 6-digit code → signed in, the Apple ID sheet on iOS, or Google:
/// its own sheet inside the app on iOS, else its page in the browser,
/// finished when the return link reopens the app. All
/// pass the same birth-year gate and KVKK consent first (CONSENT-01).
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.method = SignInMethod.email,
    this.onAppleName,
  });

  final SignInMethod method;

  /// Receives the given name Apple shares on the first sign-in.
  final void Function(String name)? onAppleName;
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  var _sent = false;
  var _busy = false;

  /// Google's page is open in the browser; the session comes back on the
  /// backend's user stream when the return link reopens the app.
  var _googleOpen = false;
  StreamSubscription<String?>? _googleReturn;

  /// Explicit consent to the privacy notice and the transfer abroad (KVKK
  /// m.9): the servers are outside Türkiye. No code is sent without it.
  var _consent = false;

  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _googleReturn?.cancel();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _go(Future<void> Function() call, VoidCallback done) async {
    setState(() => _busy = true);
    final ok = await runOnline(context, call);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) done();
  }

  /// Signed in: the birth year chosen before is declared, then a minor
  /// goes on to the parent step and an older account without a year to
  /// the year step (CONSENT-01). Everyone else returns where they were.
  Future<void> _signInWithApple(OnlineChoirController online) async {
    String? name;
    await _go(() async => name = await online.backend.signInWithApple(), () {
      // Closing Apple's sheet leaves the person here, signed out.
      if (online.backend.userId == null) return;
      final given = name;
      if (given != null) widget.onAppleName?.call(given);
      _afterSignIn();
    });
  }

  /// Opens Google (in-app sheet or browser) and waits for the session on the
  /// user stream. Closing the sheet or leaving the browser leaves the button
  /// ready to try again.
  Future<void> _signInWithGoogle(OnlineChoirController online) async {
    _googleReturn ??= online.backend.userChanges.listen((id) {
      if (id == null || !mounted) return;
      _googleReturn?.cancel();
      _googleReturn = null;
      _afterSignIn();
    });
    var outcome = GoogleSignInOutcome.canceled;
    await _go(
      () async => outcome = await online.backend.signInWithGoogle(),
      () {
        // signedIn finishes through the user stream above; canceled stays.
        setState(() => _googleOpen = outcome == GoogleSignInOutcome.browser);
        if (outcome == GoogleSignInOutcome.notOpened) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(CT.of(context).googleNotOpened)),
            );
        }
      },
    );
  }

  Widget _google(OnlineChoirController online, CT text) => ChoirPage(
    title: text.googleTitle,
    crumb: text.tabLabel,
    subtitle: _googleOpen ? text.googleWaiting : text.googleBody,
    bottom: GoogleSignInButton(
      key: const Key('sign_in_google'),
      label: text.continueWithGoogle,
      busy: _busy,
      onPressed: _consent && !_busy ? () => _signInWithGoogle(online) : null,
    ),
    children: [_consentBox(online, text)],
  );

  Widget _consentBox(OnlineChoirController online, CT text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            key: const Key('sign_in_consent'),
            value: _consent,
            onChanged: (v) => setState(() => _consent = v ?? false),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(text.consentText, style: TT.small),
            ),
          ),
        ],
      ),
      TextLink(
        text.privacyLink,
        onTap: () => online.openUrl(Uri.parse(text.privacyUrl)),
      ),
    ],
  );

  Widget _apple(OnlineChoirController online, CT text) => ChoirPage(
    title: text.appleTitle,
    crumb: text.tabLabel,
    subtitle: text.appleBody,
    bottom: AppleSignInButton(
      key: const Key('sign_in_apple'),
      label: text.continueWithApple,
      busy: _busy,
      onPressed: _consent && !_busy ? () => _signInWithApple(online) : null,
    ),
    children: [_consentBox(online, text)],
  );

  Future<void> _afterSignIn() async {
    final nav = Navigator.of(context);
    final consent = AccountConsentScope.read(context);
    if (consent == null) {
      nav.pop();
      return;
    }
    setState(() => _busy = true);
    await consent.refresh();
    if (!mounted) return;
    setState(() => _busy = false);
    final Widget? next = switch (consent.gate) {
      ConsentGate.needsBirthYear => const BirthYearScreen(),
      ConsentGate.needsParent => const ParentConsentScreen(),
      _ => null,
    };
    if (next == null) {
      nav.pop();
    } else {
      nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => next));
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = OnlineChoirScope.of(context);
    final consent = AccountConsentScope.maybeOf(context);
    // CONSENT-01: the age comes before any e-mail is sent. Under 13 the
    // e-mail step never opens on this device in this run.
    if (consent != null && !online.signedIn && !_sent) {
      if (consent.underAgeBlocked) return const UnderAgePage();
      if (consent.pendingBirthYear == null) {
        return BirthYearPage(
          onChosen: (year) async => consent.rememberBirthYear(year),
        );
      }
    }
    final text = CT.of(context);
    if (widget.method == SignInMethod.apple) return _apple(online, text);
    if (widget.method == SignInMethod.google) return _google(online, text);
    final email = _email.text.trim();
    final send = _emailShape.hasMatch(email) && _consent && !_busy
        ? () => _go(
            () => online.backend.sendEmailCode(email),
            () => setState(() => _sent = true),
          )
        : null;
    final verify = _code.text.trim().length == 6 && !_busy
        ? () => _go(
            () => online.backend.verifyEmailCode(email, _code.text),
            _afterSignIn,
          )
        : null;
    return ChoirPage(
      title: text.signInTitle,
      crumb: text.tabLabel,
      subtitle: _sent ? text.codeSentTo(email) : text.signInBody,
      bottom: _sent
          ? BigButton(
              key: const Key('sign_in_verify'),
              label: text.verify,
              busy: _busy,
              onPressed: verify,
            )
          : BigButton(
              key: const Key('sign_in_send'),
              label: text.sendCode,
              busy: _busy,
              onPressed: send,
            ),
      children: [
        if (!_sent) ...[
          TextField(
            key: const Key('sign_in_email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.none,
            autofillHints: const [AutofillHints.email],
            // Return sends the code once the address and consent are in.
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => send?.call(),
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.emailField),
          ),
          const SizedBox(height: 12),
          _consentBox(online, text),
        ] else ...[
          TextField(
            key: const Key('sign_in_code'),
            controller: _code,
            // The code screen has one job: the keyboard is up on arrival and
            // only takes the six digits (pasted spaces are dropped).
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            autofillHints: const [AutofillHints.oneTimeCode],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => verify?.call(),
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.codeField),
          ),
          TextLink(
            text.otherEmail,
            onTap: () => setState(() {
              _sent = false;
              _code.clear();
            }),
          ),
        ],
      ],
    );
  }
}
