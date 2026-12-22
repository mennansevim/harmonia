import '../domain/choir.dart';
import '../domain/festival.dart';

/// The choir server (ADR-041) as the app sees it: sign-in, choirs, invites,
/// join requests and the roster. Every call is checked again on the server;
/// nothing here grants access by itself. Supabase in the app
/// ([SupabaseChoirBackend]), an in-memory copy in tests.
/// Where Google's sign-in page returns to: the app's own URL scheme, opened
/// by the system and finished in the app (iOS Info.plist, Android manifest
/// and the server's redirect allow-list all list it).
const googleReturnLink = 'com.mennansevim.vocalart://login-callback';

/// Vocalart's Google OAuth clients (developer account's `vocalart` Google
/// Cloud project, LOGIN-05; not the choir account). Client
/// IDs are public; the web one is also the server's audience. A build can
/// override them; an empty one keeps that platform's Google in the browser.
class GoogleClients {
  static const ios = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue:
        '225197160538-2bn8e2mu8bvf2boshcdijiq3rulf0kqe.apps.googleusercontent.com',
  );
  static const web = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '225197160538-4i2rah17f9jte0g8ncj2p0io4l2juv3q.apps.googleusercontent.com',
  );
}

/// How a Google sign-in attempt ended on this side.
enum GoogleSignInOutcome {
  /// The in-app sheet signed the person in.
  signedIn,

  /// The person closed the in-app sheet: nobody is signed in, no error.
  canceled,

  /// Google's page is open in the browser; the session comes back later.
  browser,

  /// Neither the sheet nor a browser could open.
  notOpened,
}

abstract interface class ChoirBackend {
  /// The signed-in user id, or null.
  String? get userId;

  /// The signed-in email, for the account row.
  String? get email;

  /// Fires when someone signs in or out.
  Stream<String?> get userChanges;

  /// Sends a 6-digit sign-in code to [email].
  Future<void> sendEmailCode(String email);

  /// Signs in with the code from the mail.
  Future<void> verifyEmailCode(String email, String code);

  /// Signs in with the Apple ID on this iPhone (native sheet, then the
  /// server checks Apple's token). Returns the given name Apple shares on
  /// the very first sign-in, or null. Closing the sheet signs no one in and
  /// is not an error: [userId] simply stays null.
  Future<String?> signInWithApple();

  /// Signs in with Google. Where the app has a native Google client (iOS),
  /// Google's own sheet opens inside the app and the server checks its ID
  /// token ([GoogleSignInOutcome.signedIn] or [GoogleSignInOutcome.canceled]).
  /// Otherwise, or when that sheet cannot start, Google's page opens in the
  /// browser and the session arrives later on [userChanges] through the
  /// return link ([googleReturnLink]).
  Future<GoogleSignInOutcome> signInWithGoogle();

  Future<void> signOut();

  /// Deletes the account for good: the person's own recordings leave the
  /// choir's Drive, their memberships, requests, takes and notes leave the
  /// server, and they are signed out. A conductor deletes their choir first
  /// ([BackendProblem.conductsChoir]).
  Future<void> deleteAccount();

  /// Choirs the user is an approved member of, with their own row.
  Future<List<OnlineChoir>> myChoirs();

  /// The user's own requests: pending ones, and decided ones for 30 days.
  Future<List<JoinRequest>> myJoinRequests();

  Future<String> createChoir(String name, String conductorName);
  Future<void> deleteChoir(String choirId);

  Future<String> createInvite(String choirId, {int validDays, int? maxUses});
  Future<List<Invite>> invites(String choirId);
  Future<void> revokeInvite(String code);

  /// The choir name behind a code, before asking to join.
  Future<String> previewInvite(String code);
  Future<String> requestJoin(String code, String name, ChoirPart? part);
  Future<void> cancelJoinRequest(String requestId);

  /// Pending requests of a choir (conductor only).
  Future<List<JoinRequest>> joinRequests(String choirId);
  Future<void> decideJoin(
    String requestId, {
    required bool approve,
    ChoirPart? part,
  });

  Future<List<ChoirMember>> members(String choirId);
  Future<void> setMemberPart(String choirId, String userId, ChoirPart part);
  Future<void> setSectionLeader(String choirId, String userId, bool leads);

  /// The conductor removes a singer, or a singer leaves ([userId] is self).
  Future<void> removeMember(String choirId, String userId);

  /// Whether the choir's Drive is connected; the account only for the
  /// conductor.
  Future<DriveStatus> driveStatus(String choirId);

  /// The festival guide's entries kept on the server (STRAT-03 Faz 6);
  /// readable signed in or not. Empty on a server without the table.
  Future<List<Festival>> festivals();

  /// The Google consent page that connects the choir's Drive (conductor).
  Future<Uri> startDriveConnect(String choirId);
}

class DriveStatus {
  const DriveStatus({required this.connected, this.email});
  final bool connected;
  final String? email;
}

/// A choir and the user's place in it.
class OnlineChoir {
  const OnlineChoir({required this.choir, required this.me});
  final Choir choir;
  final ChoirMember me;

  String get id => choir.id;
  bool get iConduct => me.isConductor;
}

enum JoinStatus { pending, approved, declined }

class JoinRequest {
  const JoinRequest({
    required this.id,
    required this.choirId,
    required this.userId,
    required this.displayName,
    required this.status,
    required this.createdAt,
    this.choirName,
    this.wantedPart,
  });
  final String id;
  final String choirId;
  final String userId;
  final String displayName;
  final JoinStatus status;
  final DateTime createdAt;

  /// Only on the requester's own list.
  final String? choirName;
  final ChoirPart? wantedPart;
}

/// Why a server call was refused, in words the screens can show.
enum BackendProblem {
  /// Expired, revoked, used up or mistyped.
  inviteInvalid,
  alreadyMember,
  alreadyDecided,
  notAllowed,
  wrongCode,

  /// The conductor has not connected the choir's Google Drive yet.
  driveMissing,

  /// A conductor's account goes only after their choir is deleted.
  conductsChoir,

  /// A 13–17 year old's parent has not confirmed yet, or no birth year was
  /// declared (CONSENT-01): no choir set-up or join request.
  consentRequired,

  /// The conductor closed the assignment: it takes no more recordings.
  assignmentClosed,

  /// The server holds something newer that rules this change out (a take
  /// was sent meanwhile, a work is in use).
  outOfDate,
  offline,
  unknown,
}

class ChoirBackendException implements Exception {
  const ChoirBackendException(this.problem, [this.detail = '']);
  final BackendProblem problem;
  final String detail;

  /// Maps the server functions' exception texts.
  factory ChoirBackendException.fromMessage(String message) {
    final m = message.toLowerCase();
    final problem = switch (m) {
      _ when m.contains('invite not valid') => BackendProblem.inviteInvalid,
      _ when m.contains('already a member') => BackendProblem.alreadyMember,
      _ when m.contains('already decided') => BackendProblem.alreadyDecided,
      _ when m.contains('conducts a choir') => BackendProblem.conductsChoir,
      _ when m.contains('parental_consent_required') =>
        BackendProblem.consentRequired,
      _ when m.contains('assignment is closed') =>
        BackendProblem.assignmentClosed,
      _
          when m.contains('has takes') ||
              m.contains('has changed') ||
              m.contains('in use') ||
              m.contains('unknown work') =>
        BackendProblem.outOfDate,
      _
          when m.contains('not allowed') ||
              m.contains('only the conductor') ||
              m.contains('no such') =>
        BackendProblem.notAllowed,
      _
          when m.contains('token') &&
              (m.contains('expired') || m.contains('invalid')) =>
        BackendProblem.wrongCode,
      _ => BackendProblem.unknown,
    };
    return ChoirBackendException(problem, message);
  }

  @override
  String toString() => 'ChoirBackendException(${problem.name}: $detail)';
}
