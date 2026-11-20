import 'package:resonia/application/account_consent_controller.dart';
import 'package:resonia/domain/account_consent.dart';

/// CONSENT-01 server in memory: the RPCs and the parent e-mail function.
class FakeConsentBackend implements ConsentBackend {
  AccountConsent current = AccountConsent.undeclared;
  final declared = <int>[];
  final sends = <(String, String?)>[];
  int fetches = 0;

  /// Thrown by the next parent e-mail request, then cleared.
  ConsentException? sendError;

  @override
  Future<AccountConsent> myConsent() async {
    fetches++;
    return current;
  }

  @override
  Future<AccountConsent> declareBirthYear(int year) async {
    declared.add(year);
    if (current.status != ConsentStatus.undeclared) {
      throw const ConsentException('birth_year_already_set');
    }
    final band = ageBandFor(year, DateTime.now().toUtc().year);
    if (band == AgeBand.underMinimum) {
      throw const ConsentException('under_minimum_age');
    }
    final adult = band == AgeBand.adult;
    return current = AccountConsent(
      status: adult ? ConsentStatus.notRequired : ConsentStatus.pending,
      ageBand: band,
      birthYear: year,
      consentRequired: !adult,
    );
  }

  @override
  Future<ParentConsentSent> requestParentConsent(
    String parentEmail, {
    String? parentName,
  }) async {
    final error = sendError;
    if (error != null) {
      sendError = null;
      throw error;
    }
    sends.add((parentEmail, parentName));
    final expires = DateTime.now().toUtc().add(const Duration(days: 7));
    current = current.copyWith(
      status: ConsentStatus.pending,
      parentEmailMasked: 'v***@o***.org',
      expiresAt: expires,
      lastSentAt: DateTime.now().toUtc(),
    );
    return ParentConsentSent(
      parentEmailMasked: 'v***@o***.org',
      expiresAt: expires,
    );
  }

  /// The parent pressed "Onaylıyorum".
  void confirm() => current = current.copyWith(status: ConsentStatus.confirmed);

  /// A minor's account as the server would hold it.
  static AccountConsent minor({bool sent = false}) => AccountConsent(
    status: ConsentStatus.pending,
    ageBand: AgeBand.minor,
    birthYear: DateTime.now().toUtc().year - 15,
    consentRequired: true,
    parentEmailMasked: sent ? 'v***@o***.org' : null,
    expiresAt: sent
        ? DateTime.now().toUtc().add(const Duration(days: 7))
        : null,
  );
}
