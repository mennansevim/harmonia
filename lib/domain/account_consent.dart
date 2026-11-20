/// Account age and parental consent (CONSENT-01, user decision 2026-11-16).
///
/// The age is the user's own declaration of a birth year, not a verified
/// identity; the age is only the year difference (no birthday is asked).
/// Under 13 there is no account; 13–17 needs a parent's confirmation by an
/// e-mailed link before choir set-up/join and a Premium purchase; 18+ needs
/// nothing more. Practice without an account is never affected.
library;

const int minimumAccountAge = 13;
const int adultAge = 18;

/// Server error label: the action needs a declared adult age or a parent's
/// confirmation (`create_choir`, `request_join`, `verify-subscription`).
const String kParentalConsentRequired = 'parental_consent_required';

enum AgeBand { underMinimum, minor, adult }

/// The band for [birthYear] in [currentYear] (UTC year, like the server).
AgeBand ageBandFor(int birthYear, int currentYear) {
  final age = currentYear - birthYear;
  if (age < minimumAccountAge) return AgeBand.underMinimum;
  if (age < adultAge) return AgeBand.minor;
  return AgeBand.adult;
}

enum ConsentStatus { undeclared, notRequired, pending, confirmed, revoked }

ConsentStatus _status(Object? raw) => switch (raw) {
  'not_required' => ConsentStatus.notRequired,
  'pending' => ConsentStatus.pending,
  'confirmed' => ConsentStatus.confirmed,
  'revoked' => ConsentStatus.revoked,
  _ => ConsentStatus.undeclared,
};

DateTime? _time(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toUtc() : null;

/// `my_account_consent()` as the server answered it.
class AccountConsent {
  const AccountConsent({
    required this.status,
    this.ageBand,
    this.birthYear,
    this.consentRequired = false,
    this.parentEmailMasked,
    this.requestedAt,
    this.expiresAt,
    this.lastSentAt,
  });

  factory AccountConsent.fromJson(Object? json) {
    final m = json is Map ? json : const {};
    return AccountConsent(
      status: _status(m['status']),
      ageBand: switch (m['ageBand']) {
        'adult' => AgeBand.adult,
        'minor' => AgeBand.minor,
        _ => null,
      },
      birthYear: (m['birthYear'] as num?)?.toInt(),
      consentRequired: m['consentRequired'] == true,
      parentEmailMasked: m['parentEmailMasked'] as String?,
      requestedAt: _time(m['requestedAt']),
      expiresAt: _time(m['expiresAt']),
      lastSentAt: _time(m['lastSentAt']),
    );
  }

  static const undeclared = AccountConsent(status: ConsentStatus.undeclared);

  final ConsentStatus status;

  /// Null while no birth year is declared.
  final AgeBand? ageBand;
  final int? birthYear;
  final bool consentRequired;

  /// `v***@g***.com`; the full address is never kept.
  final String? parentEmailMasked;
  final DateTime? requestedAt;
  final DateTime? expiresAt;
  final DateTime? lastSentAt;

  /// Choir set-up/join and buying Premium are open.
  bool get allowsAccountActions =>
      status == ConsentStatus.notRequired || status == ConsentStatus.confirmed;

  /// A link went to a parent and is still valid at [now].
  bool linkLive(DateTime now) =>
      status == ConsentStatus.pending &&
      parentEmailMasked != null &&
      expiresAt != null &&
      expiresAt!.isAfter(now);

  AccountConsent copyWith({
    ConsentStatus? status,
    String? parentEmailMasked,
    DateTime? expiresAt,
    DateTime? lastSentAt,
  }) => AccountConsent(
    status: status ?? this.status,
    ageBand: ageBand,
    birthYear: birthYear,
    consentRequired: consentRequired,
    parentEmailMasked: parentEmailMasked ?? this.parentEmailMasked,
    requestedAt: requestedAt,
    expiresAt: expiresAt ?? this.expiresAt,
    lastSentAt: lastSentAt ?? this.lastSentAt,
  );
}

/// What the account may do now, for the screens.
enum ConsentGate {
  /// No account: nothing to gate.
  signedOut,

  /// The server has not answered yet (or could not); the server still
  /// enforces, so the action is attempted.
  unknown,

  /// Signed in without a declared birth year (accounts made before this).
  needsBirthYear,

  /// A minor waiting for (or without) a parent's confirmation.
  needsParent,
  allowed,
}

/// Every error label the consent calls can return, as user text.
/// [retryAfterSeconds] fills the rate-limit message.
String consentErrorText(
  String code,
  String Function(String tr, String en) tr, {
  int? retryAfterSeconds,
}) => switch (code) {
  'birth_year_invalid' => tr(
    'Bu doğum yılı geçerli değil.',
    'That birth year is not valid.',
  ),
  'under_minimum_age' => tr(
    'Vocalart hesabı 13 yaş ve üzeri içindir.',
    'A Vocalart account is for ages 13 and up.',
  ),
  'birth_year_already_set' => tr(
    'Doğum yılın zaten kayıtlı; değiştirilemez.',
    'Your birth year is already saved and cannot be changed.',
  ),
  'unauthorized' => tr(
    'Oturumun kapanmış. Yeniden giriş yap.',
    'You are signed out. Sign in again.',
  ),
  'invalid_json' => tr(
    'İstek okunamadı. Yeniden dene.',
    'The request could not be read. Try again.',
  ),
  'parent_email_invalid' => tr(
    'Bu e-posta adresi geçerli görünmüyor.',
    'That e-mail address does not look valid.',
  ),
  'parent_email_same_as_account' => tr(
    'Velinin adresi senin hesap adresinden farklı olmalı.',
    'Your parent\'s address must differ from your own account address.',
  ),
  'email_not_configured' => tr(
    'E-posta gönderimi şu an kapalı. Daha sonra yeniden dene.',
    'Sending e-mail is switched off right now. Try again later.',
  ),
  'birth_year_required' => tr(
    'Önce doğum yılını gir.',
    'Enter your birth year first.',
  ),
  'consent_not_required' => tr(
    'Senin için veli onayı gerekmiyor.',
    'You do not need a parent\'s confirmation.',
  ),
  'already_confirmed' => tr(
    'Velin zaten onayladı.',
    'Your parent has already confirmed.',
  ),
  'consent_revoked' => tr(
    'Veli onayı geri alınmış. Yardım için destekle iletişime geç.',
    'The parent\'s confirmation was withdrawn. Contact support for help.',
  ),
  'rate_limited' when retryAfterSeconds != null && retryAfterSeconds > 0 => tr(
    'Biraz bekle: $retryAfterSeconds sn sonra yeniden gönderebilirsin.',
    'Please wait: you can send again in $retryAfterSeconds s.',
  ),
  'rate_limited' => tr(
    'Bugünlük gönderim hakkın doldu. Yarın yeniden dene.',
    'You have used today\'s sends. Try again tomorrow.',
  ),
  'email_send_failed' => tr(
    'E-posta gönderilemedi. Adresi kontrol edip yeniden dene.',
    'The e-mail could not be sent. Check the address and try again.',
  ),
  kParentalConsentRequired => tr(
    'Bunun için velinin onayı gerekiyor.',
    'This needs your parent\'s confirmation.',
  ),
  'network' => tr(
    'Bağlantı yok. İnternetini kontrol edip yeniden dene.',
    'No connection. Check your internet and try again.',
  ),
  _ => tr(
    'Bir şey ters gitti. Yeniden dene.',
    'Something went wrong. Try again.',
  ),
};
