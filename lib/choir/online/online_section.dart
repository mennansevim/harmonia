import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../application/account_consent_controller.dart';
import '../../domain/account_consent.dart';
import '../../trainer/ui/kit.dart';
import '../app/choir_entry.dart';
import '../app/choir_scope.dart';
import '../app/choir_screen.dart';
import '../app/choir_text.dart';
import '../app/home_text.dart';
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

/// The Koro tab when the build has a server: the way in before a choir, the
/// person's choirs after it. Every state has one main action.
class OnlineChoirSection extends StatefulWidget {
  const OnlineChoirSection({
    super.key,
    this.deviceChoirs = const [],
    this.onOpen,
    this.autoOpen = false,
  });

  /// Choirs kept on this device and the way to open a package: under the
  /// online choirs, above the account.
  final List<Widget> deviceChoirs;

  /// Shows a choir that is on this phone now. Null opens its home page on
  /// top of the current one.
  final ValueChanged<String>? onOpen;

  /// A singer's only choir opens by itself: right after the conductor's
  /// approval, or after signing in on a new phone.
  final bool autoOpen;

  @override
  State<OnlineChoirSection> createState() => _OnlineChoirSectionState();
}

class _OnlineChoirSectionState extends State<OnlineChoirSection> {
  /// The choir being read onto this phone.
  String? _opening;

  /// Tried by itself once; a failure leaves the list and its tap.
  final _tried = <String>{};

  /// Reads the choir onto this phone when it is not there yet, then shows
  /// its home page. A conductor without a connected Drive sets that up
  /// first: assignments and takes have nowhere to go before it.
  Future<void> _open(OnlineChoir c) async {
    if (_opening != null) return;
    final id = c.id;
    final store = ChoirScope.read(context).store;
    final backend = OnlineChoirScope.read(context).backend;
    final nav = Navigator.of(context);
    final onOpen = widget.onOpen;
    // The shell swaps this page for the choir's home as soon as the choir
    // is here; a page left by hand must not pull the person back.
    final swapped = widget.autoOpen;
    Future<void> setUp() => nav.push(
      MaterialPageRoute<void>(builder: (_) => OnlineChoirScreen(choirId: id)),
    );
    if (store.remote == null) return setUp();
    if (store.isOnline(id)) {
      // The copy here opens at once; news arrives behind it.
      unawaited(store.sync.refresh(id));
    } else {
      setState(() => _opening = id);
      var ready = true;
      final ok = await runOnline(context, () async {
        if (c.iConduct) {
          ready = (await backend.driveStatus(id)).connected;
        }
        if (ready) await store.syncOnline(id);
      });
      if (mounted) setState(() => _opening = null);
      if (!ok || (!mounted && !swapped)) return;
      if (!ready || !store.isOnline(id)) return setUp();
    }
    if (onOpen != null) return onOpen(id);
    if (!nav.mounted) return;
    await nav.push(
      MaterialPageRoute<void>(builder: (_) => ChoirScreen(choirId: id)),
    );
  }

  /// The one choir to open without a tap, if there is one.
  OnlineChoir? _own(OnlineChoirController online) {
    if (!widget.autoOpen || !online.signedIn || !online.settled) return null;
    if (online.problem != null || online.waiting.isNotEmpty) return null;
    if (online.choirs.length != 1) return null;
    // An open age or parent question is asked on this page first.
    final gate = AccountConsentScope.maybeOf(context)?.gate;
    if (gate != null && gate != ConsentGate.allowed) return null;
    final c = online.choirs.single;
    final store = ChoirScope.of(context).store;
    return c.iConduct || store.remote == null || store.isOnline(c.id)
        ? null
        : c;
  }

  @override
  Widget build(BuildContext context) {
    final online = OnlineChoirScope.of(context);
    final text = CT.of(context);
    final deviceChoirs = widget.deviceChoirs;
    final own = _own(online);
    if (own != null && _opening == null && _tried.add(own.id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open(own);
      });
    }
    void open(Widget page) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    if (!online.signedIn) {
      // STRAT-03 Faz 1: the way in names the two jobs, joining with a code
      // or setting a choir up; both start by signing in.
      void signIn() => open(const SignInScreen());
      return ChoirEntryView(
        title: text.entryTitle,
        body: text.entryBody,
        primary: BigButton(
          key: const Key('online_sign_in'),
          label: text.haveInvite,
          icon: Ic.qrCode,
          onPressed: signIn,
        ),
        more: [
          ConductorEntry(
            question: text.entryConductor,
            action: OutlinedButton.icon(
              key: const Key('online_sign_in_setup'),
              onPressed: signIn,
              icon: const Icon(Ic.plus, size: 18),
              label: Text(text.setUpChoir),
            ),
            note: text.entrySignInFirst,
          ),
          const SizedBox(height: 12),
          ...deviceChoirs,
        ],
      );
    }
    void join() {
      if (consentAllows(context)) open(const JoinChoirScreen());
    }

    Future<void> create() async {
      if (!consentAllows(context)) return;
      final id = await showTrainerSheet<String>(
        context,
        (_) => const _CreateOnlineSheet(),
      );
      if (id != null && context.mounted) {
        toast(context, text.created);
        open(OnlineChoirScreen(choirId: id));
      }
    }

    void withdraw(JoinRequest r) =>
        runOnline(context, () => online.act((b) => b.cancelJoinRequest(r.id)));

    /// Joining or setting up once a choir or a request is already there.
    List<Widget> another() => [
      const SizedBox(height: 16),
      OutlinedButton.icon(
        key: const Key('online_join'),
        onPressed: join,
        icon: const Icon(Ic.qrCode, size: 18),
        label: Text(text.joinWithCode),
      ),
      TextLink(text.createOnline, onTap: create),
    ];

    final waiting = online.waiting;
    final nothing = online.choirs.isEmpty && waiting.isEmpty;
    final List<Widget> main;
    if (nothing && online.problem != null) {
      // The list could not be read: "no choir yet" would be a guess.
      main = [
        const SizedBox(height: 40),
        Text(
          text.backendProblem(online.problem!),
          textAlign: TextAlign.center,
          style: TT.h3,
        ),
        const SizedBox(height: 20),
        BigButton(
          label: text.retry,
          icon: Ic.refreshCw,
          busy: online.loading,
          onPressed: online.loading ? null : online.refresh,
        ),
      ];
    } else if (nothing && !online.settled) {
      main = const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 80),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    } else if (nothing) {
      main = [
        ChoirEntryView(
          title: text.entryTitle,
          body: text.entryBody,
          primary: BigButton(
            key: const Key('online_join'),
            label: text.joinWithCode,
            icon: Ic.qrCode,
            onPressed: join,
          ),
          more: [
            ConductorEntry(
              question: text.entryConductor,
              action: OutlinedButton.icon(
                key: const Key('online_create'),
                onPressed: create,
                icon: const Icon(Ic.plus, size: 18),
                label: Text(text.createOnline),
              ),
            ),
          ],
        ),
      ];
    } else if (online.choirs.isEmpty && waiting.length == 1) {
      final request = waiting.single;
      main = [
        ChoirEntryView(
          asked: true,
          title: text.waitingApproval,
          body: text.waitingBody(request.choirName ?? ''),
          primary: BigButton(
            key: const Key('online_waiting_check'),
            label: text.waitingCheck,
            icon: Ic.refreshCw,
            busy: online.loading,
            onPressed: online.loading ? null : online.refresh,
          ),
          more: [
            const SizedBox(height: 4),
            TextLink(
              text.cancelRequest,
              key: Key('online_request_${request.id}'),
              onTap: () => withdraw(request),
            ),
          ],
        ),
        ...another(),
      ];
    } else if (own != null && _opening == own.id) {
      main = [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 80),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Semantics(
                liveRegion: true,
                child: Text(
                  text.openingChoir(own.choir.name),
                  textAlign: TextAlign.center,
                  style: TT.body,
                ),
              ),
            ],
          ),
        ),
      ];
    } else {
      main = [
        Semantics(header: true, child: Text(text.myOnlineChoirs, style: TT.h1)),
        const SizedBox(height: 16),
        for (final c in online.choirs)
          ChoirRow(
            key: Key('online_choir_${c.id}'),
            icon: Ic.users,
            title: c.choir.name,
            subtitle: _role(text, c.me),
            trailing: _opening == c.id
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: _opening != null ? null : () => _open(c),
          ),
        for (final r in waiting)
          ChoirRow(
            key: Key('online_request_${r.id}'),
            icon: Ic.hourglass,
            title: r.choirName ?? '',
            subtitle: text.waitingApproval,
            trailing: TextButton(
              onPressed: () => withdraw(r),
              child: Text(text.cancelRequest),
            ),
          ),
        ...another(),
      ];
    }
    final email = online.backend.email?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!nothing && online.problem != null)
          AppCard(
            border: TC.peach,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text.backendProblem(online.problem!), style: TT.body),
                TextLink(text.retry, onTap: online.refresh),
              ],
            ),
          ),
        const ConsentGateCard(),
        ...main,
        const SizedBox(height: 12),
        ...deviceChoirs,
        Caption(text.caps(text.account)),
        RowGroup(
          children: [
            GroupRow(
              title: email.isEmpty
                  ? text.signedInNoEmail
                  : text.signedInAs(email),
              trailing: TextButton(
                key: const Key('online_sign_out'),
                onPressed: () => runOnline(context, online.signOut),
                child: Text(text.signOut),
              ),
            ),
            GroupRow(
              key: const Key('online_delete_account'),
              title: text.deleteAccount,
              dim: true,
              onTap: () => _deleteAccount(context, online),
            ),
          ],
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
