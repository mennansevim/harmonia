import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/account_consent_controller.dart';
import '../../application/premium_entitlement.dart';
import '../../choir/online/consent_screens.dart';
import '../../domain/account_consent.dart';
import '../../choir/online/online_choir_controller.dart';
import '../../choir/online/online_section.dart' show SignInScreen;
import '../../infrastructure/purchases/purchase_service.dart';
import '../../infrastructure/purchases/store_price_format.dart';
import '../../infrastructure/purchases/subscription_management.dart';
import '../ui/kit.dart';
import '../../domain/lang.dart';
import '../domain/pro_plan.dart';
import 'human_review_preview_screen.dart';

enum _Plan { premium, plus, choir }

/// Transparent membership page. Premium is sold only when the build can
/// (a [PremiumScope] exists: server configured, iOS/Android) and the store
/// returns its products; prices come only from the store (ADR-043, PAY-03).
/// Otherwise the price stays "not set" and the call to action disabled.
/// Plus is a real educator's written review, never AI text. The choir
/// module is a separate product (ADR-040): it is not part of Premium or
/// Plus.
class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key, this.sales});

  /// Replaces [ProPlan.salesEnabled] so the store flow can be tested while
  /// the shipped switch stays off.
  final bool? sales;
  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  _Plan _plan = _Plan.premium;

  /// Null until the store answers; [ProductCatalog.empty] when this build
  /// cannot sell.
  ProductCatalog? _catalog;
  PremiumEntitlement? _entitlement;
  PremiumPlan _period = PremiumPlan.yearly;
  bool _buying = false;
  bool _restoring = false;
  String? _error;
  String? _info;

  /// The subscription is on another account: the way out is the store's
  /// subscription page.
  bool _showManage = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entitlement = PremiumScope.maybeOf(context);
    if (identical(entitlement, _entitlement) && _catalog != null) return;
    _entitlement = entitlement;
    _loadCatalog();
  }

  bool get _salesOn => widget.sales ?? ProPlan.salesEnabled;

  void _loadCatalog() {
    final purchases = _salesOn ? _entitlement?.purchases : null;
    if (purchases == null) {
      _catalog = ProductCatalog.empty;
      return;
    }
    _catalog = null;
    purchases.loadCatalog().then((catalog) {
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        if (catalog.product(_period) == null) {
          _period = catalog.yearly != null
              ? PremiumPlan.yearly
              : PremiumPlan.monthly;
        }
      });
    });
  }

  /// Purchases are tied to an account on the server: the choir's email
  /// code sign-in opens and returns here when done.
  Future<void> _signIn() async {
    if (OnlineChoirScope.maybeOf(context) == null) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SignInScreen()));
  }

  Future<void> _buy(ProductCatalog catalog) async {
    final entitlement = _entitlement;
    final purchases = entitlement?.purchases;
    final product = catalog.product(_period);
    if (entitlement == null || purchases == null || product == null) return;
    if (!entitlement.signedIn) return _signIn();
    // CONSENT-01: a minor's parent confirms before buying or restoring.
    if (!consentAllows(context)) return;
    setState(() {
      _buying = true;
      _error = null;
      _info = null;
      _showManage = false;
    });
    PurchaseResult result;
    try {
      result = await purchases.buy(
        product,
        offerToken: catalog.offerTokenFor(_period),
      );
    } catch (_) {
      result = const PurchaseResult(PurchaseOutcome.error);
    }
    if (result.isSuccess) await entitlement.refresh();
    if (!mounted) return;
    setState(() {
      _buying = false;
      _show(result, restoring: false);
    });
  }

  Future<void> _restore() async {
    final entitlement = _entitlement;
    final purchases = entitlement?.purchases;
    if (entitlement == null || purchases == null) return;
    if (!entitlement.signedIn) return _signIn();
    // CONSENT-01: a minor's parent confirms before buying or restoring.
    if (!consentAllows(context)) return;
    setState(() {
      _restoring = true;
      _error = null;
      _showManage = false;
      _info = tr('Satın almalar geri yükleniyor…', 'Restoring purchases…');
    });
    PurchaseResult result;
    try {
      result = await purchases.restorePurchases();
    } catch (_) {
      result = const PurchaseResult(PurchaseOutcome.error);
    }
    if (result.isSuccess) await entitlement.refresh();
    if (!mounted) return;
    setState(() {
      _restoring = false;
      _show(result, restoring: true);
    });
  }

  void _show(PurchaseResult result, {required bool restoring}) {
    if (result.code == kParentalConsentRequired) {
      // The server refused: catch the device up so the gate shows.
      AccountConsentScope.read(context)?.refresh();
    }
    _info = null;
    _error = null;
    _showManage = result.code == kOtherAccountCode;
    switch (result.outcome) {
      case PurchaseOutcome.success:
        _info = tr('Premium açıldı. Teşekkürler!', 'Premium is on. Thank you!');
      case PurchaseOutcome.canceled:
        break;
      case PurchaseOutcome.pending:
        _info = tr(
          'Ödeme onay bekliyor. Onaylanınca Premium kendiliğinden açılır.',
          'The payment is awaiting approval. Premium opens by itself once '
              'it is approved.',
        );
      case PurchaseOutcome.unavailable:
        _error = tr(
          'Mağazaya şu an ulaşılamıyor.',
          'The store cannot be reached right now.',
        );
      case PurchaseOutcome.error:
        _error = switch (result.code) {
          kOtherAccountCode => tr(
            'Bu abonelik başka bir Vocalart hesabına bağlı. O hesapla giriş '
                'yap ya da aboneliği mağazadan yönet.',
            'This subscription belongs to another Vocalart account. Sign in '
                'with that account or manage it in the store.',
          ),
          kPurchaseVoidedCode => tr(
            'Bu satın alma mağaza tarafından iade edildi veya geri çekildi. '
                'Premium yeniden açılamaz.',
            'This purchase was refunded or revoked by the store. Premium '
                'cannot be restored from it.',
          ),
          kPurchaseEnvironmentDisabledCode => tr(
            'Bu satın alma farklı bir mağaza ortamına ait. Test satın '
                'almaları canlı Premium açamaz.',
            'This purchase belongs to a different store environment. Test '
                'purchases cannot unlock live Premium.',
          ),
          kNothingToRestoreCode => tr(
            'Bu mağaza hesabında etkin bir Premium aboneliği bulunamadı.',
            'No active Premium subscription was found on this store account.',
          ),
          kStoreErrorCode when result.message != null => result.message,
          kParentalConsentRequired => consentErrorText(
            kParentalConsentRequired,
            tr,
          ),
          kResultTimeoutCode => tr(
            'Sonuç gelmedi. Ödeme yapıldıysa Premium birazdan kendiliğinden '
                'açılır.',
            'No result arrived. If you paid, Premium opens by itself shortly.',
          ),
          _ =>
            restoring
                ? tr(
                    'Geri yükleme tamamlanamadı. Tekrar dene.',
                    'Restoring did not finish. Try again.',
                  )
                : tr(
                    'Satın alma tamamlanamadı. Tekrar dene.',
                    'The purchase did not finish. Try again.',
                  ),
        };
    }
  }

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final premium = _plan == _Plan.premium;
    final plus = _plan == _Plan.plus;
    final choir = _plan == _Plan.choir;
    final entitlement = _entitlement;
    final catalog = _catalog;
    // The store branch exists only where this build can sell.
    final selling = premium && _salesOn && entitlement?.purchases != null;
    final ready = selling && catalog != null && catalog.isReady;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            CrumbBar(crumb: tr('AYARLAR / ÜYELİK', 'SETTINGS / MEMBERSHIP')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                children: [
                  PageTitle(
                    tr('Önce değeri gör', 'See the value first'),
                    subtitle: tr('Şeffaf üyelik', 'Transparent membership'),
                  ),
                  const SizedBox(height: 10),
                  const SizedBox(height: 16),
                  Segmented<_Plan>(
                    key: const Key('membership_tabs'),
                    values: _Plan.values,
                    selected: _plan,
                    joined: true,
                    label: (p) => switch (p) {
                      _Plan.premium => 'Premium',
                      _Plan.plus => 'Plus',
                      _Plan.choir => tr('Koro', 'Choir'),
                    },
                    onChanged: (p) => setState(() => _plan = p),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    key: Key('membership_${_plan.name}'),
                    radius: 24,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Tag(
                          ready
                              ? (entitlement!.isPremium
                                    ? tr('AÇIK', 'ACTIVE')
                                    : 'PREMIUM')
                              : premium || choir
                              ? tr('PLANLANIYOR', 'PLANNED')
                              : tr(
                                  'PİLOT · KONTENJANLI',
                                  'PILOT · LIMITED PLACES',
                                ),
                          color: TC.primary,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          choir
                              ? tr(
                                  'Koro modülü · ayrı',
                                  'Choir module · separate',
                                )
                              : premium
                              ? 'Premium'
                              : tr(
                                  'Plus · gerçek eğitimci',
                                  'Plus · a real educator',
                                ),
                          // Figma 34: the plan name is the serif title.
                          style: TT.display.copyWith(fontSize: 32),
                        ),
                        const SizedBox(height: 6),
                        if (selling && catalog == null)
                          Text(
                            tr(
                              'Fiyatlar mağazadan yükleniyor…',
                              'Loading prices from the store…',
                            ),
                            key: const Key('membership_loading'),
                            style: TT.body,
                          )
                        else if (ready)
                          ..._storePrice(catalog)
                        else
                          Text(
                            tr('Fiyat henüz belirlenmedi', 'Price not set yet'),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: TC.ink,
                            ),
                          ),
                        const SizedBox(height: 16),
                        for (final f
                            in choir
                                ? [
                                    tr(
                                      'Şefin ödevleri ve çok sesli eşlik kayıtları',
                                      'Your conductor\'s assignments and part-mixed accompaniment',
                                    ),
                                    tr(
                                      'Eşlikle öğrenme: dinle → partin önde → partin yok',
                                      'Learn with the choir: listen → part in front → part missing',
                                    ),
                                    tr(
                                      'Eşlikli kayıt ve şefin yazılı geri bildirimi',
                                      'Accompanied takes and your conductor\'s written feedback',
                                    ),
                                  ]
                                : premium
                                ? [
                                    tr(
                                      'Derslerin devamı: her becerinin ilk '
                                          'basamağından sonraki basamaklar',
                                      'The rest of the lessons: every stage '
                                          'after the first in each skill',
                                    ),
                                    tr(
                                      'Süreye göre kişisel günlük rota',
                                      'A personal daily route for your time',
                                    ),
                                    tr(
                                      'Ayrıntılı hata tekrarı ve haftalık rapor',
                                      'Detailed mistake review and a weekly report',
                                    ),
                                    tr(
                                      'Konservatuvar hazırlık programları',
                                      'Conservatoire preparation programmes',
                                    ),
                                  ]
                                : [
                                    tr(
                                      'Premium’daki her şey',
                                      'Everything in Premium',
                                    ),
                                    tr(
                                      'Ayda 1 yazılı eğitimci değerlendirmesi',
                                      'One written educator review a month',
                                    ),
                                    tr(
                                      'Açık teslim süresi ve kaydı silme seçeneği',
                                      'A clear turnaround and the option to delete your take',
                                    ),
                                  ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Ic.check, color: TC.green, size: 20),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    f,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: TC.ink,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 6),
                        if (ready)
                          ..._storeActions(catalog)
                        else ...[
                          BigButton(
                            key: Key('membership_cta'),
                            label: plus
                                ? tr('Akışı incele', 'Preview the flow')
                                : tr('Henüz satışta değil', 'Not on sale yet'),
                            onPressed: plus
                                ? () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const HumanReviewPreviewScreen(),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            choir
                                ? tr(
                                    'Koro modülü Premium ve Plus\'tan ayrı satılır; '
                                        'ses, nefes ve kulak çalışması onsuz da açık kalır. '
                                        'Koro ya da korist başına fiyat henüz belirlenmedi.',
                                    'The choir module is sold apart from Premium and Plus; '
                                        'voice, breath and ear work stay open without it. '
                                        'Per-choir or per-singer pricing is not set yet.',
                                  )
                                : premium
                                ? tr(
                                    'Satışa açıldığında deneme bitişi, yenileme tutarı, '
                                        'iptal ve satın alımı geri yükleme satın almadan '
                                        'önce görünecek. Bugün tüm çalışmalar ücretsiz.',
                                    'When it goes on sale, the trial end, renewal price, '
                                        'cancelling and restoring purchases will show before '
                                        'you buy. All practice is free today.',
                                  )
                                : tr(
                                    'Yorumu gerçek bir eğitimci yazar; yapay zekâ metni '
                                        'eğitimci yorumu diye sunulmaz. Kontenjan ve '
                                        'teslim süresi pilotta belirlenecek.',
                                    'A real educator writes the review; AI text is never '
                                        'presented as an educator\'s review. Places and '
                                        'turnaround will be set in the pilot.',
                                  ),
                            textAlign: TextAlign.center,
                            style: TT.small.copyWith(fontSize: 12.5),
                          ),
                        ],
                        if (selling) ..._footer(catalog),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _per(PremiumPlan plan) =>
      plan == PremiumPlan.yearly ? tr('yıl', 'year') : tr('ay', 'month');

  /// Plan rows and the price line, all from the store.
  List<Widget> _storePrice(ProductCatalog catalog) {
    final selected = catalog.product(_period)!;
    final yearly = catalog.yearly;
    final trialDays = catalog.hasTrial(_period)
        ? catalog.yearlyTrialDays
        : null;
    return [
      Text(
        '${selected.price} / ${_per(_period)}',
        key: const Key('membership_price'),
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: TC.ink,
        ),
      ),
      if (trialDays != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            tr(
              '$trialDays gün ücretsiz, sonra ${selected.price} / yıl',
              '$trialDays days free, then ${selected.price} / year',
            ),
            key: const Key('membership_trial'),
            style: TT.body,
          ),
        ),
      const SizedBox(height: 14),
      for (final plan in [PremiumPlan.yearly, PremiumPlan.monthly])
        if (catalog.product(plan) case final product?)
          ChoiceTile(
            key: Key('membership_period_${plan.name}'),
            label: plan == PremiumPlan.yearly
                ? tr('Yıllık', 'Yearly')
                : tr('Aylık', 'Monthly'),
            trailing: plan == PremiumPlan.yearly && yearly != null
                ? '${product.price} · ${tr('aylık', 'monthly')} '
                      '${formatLikeStorePrice(yearly.price, yearly.rawPrice / 12)}'
                : product.price,
            multi: false,
            selected: _period == plan,
            onTap: () {
              if (_buying) return;
              setState(() => _period = plan);
            },
          ),
      const SizedBox(height: 6),
    ];
  }

  /// Buy (or sign in to buy), or manage when Premium is already on.
  List<Widget> _storeActions(ProductCatalog catalog) {
    final entitlement = _entitlement!;
    if (entitlement.isPremium) {
      return [
        Text(
          tr('Premium bu hesapta açık.', 'Premium is on for this account.'),
          key: const Key('membership_active'),
          style: TT.title,
        ),
        const SizedBox(height: 12),
        SoftButton(
          key: const Key('membership_manage'),
          label: tr('Aboneliği yönet', 'Manage subscription'),
          onPressed: SubscriptionManagement.open,
        ),
      ];
    }
    final signedIn = entitlement.signedIn;
    final canSignIn = OnlineChoirScope.maybeOf(context) != null;
    final trialDays = catalog.hasTrial(_period)
        ? catalog.yearlyTrialDays
        : null;
    final label = !signedIn
        ? tr('Satın almak için giriş yap', 'Sign in to buy')
        : trialDays != null
        ? tr('$trialDays gün ücretsiz dene', 'Try $trialDays days free')
        : tr('Premium’a geç', 'Get Premium');
    return [
      if (signedIn) const ConsentGateCard(),
      if (signedIn) const SizedBox(height: 10),
      BigButton(
        key: const Key('membership_cta'),
        label: label,
        busy: _buying,
        onPressed: _buying || (!signedIn && !canSignIn)
            ? null
            : () => _buy(catalog),
      ),
      if (!signedIn)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            tr(
              'Abonelik Vocalart hesabına bağlanır; böylece başka cihazda da '
                  'geri yüklenebilir. Giriş e-postana gelen kodla yapılır.',
              'The subscription is tied to your Vocalart account, so it can '
                  'be restored on another device. You sign in with a code '
                  'sent to your email.',
            ),
            key: const Key('membership_sign_in_note'),
            textAlign: TextAlign.center,
            style: TT.small.copyWith(fontSize: 12.5),
          ),
        ),
      const SizedBox(height: 10),
      // App Review 3.1.2: period, price, auto-renewal and how to cancel are
      // stated where the purchase happens.
      Text(
        tr(
          'Abonelik, dönem bitmeden en az 24 saat önce iptal edilmezse aynı '
              'tutarla otomatik yenilenir. Ödeme mağaza hesabından alınır; '
              'aboneliği mağaza ayarlarından yönetip iptal edebilirsin.',
          'The subscription renews automatically at the same price unless '
              'cancelled at least 24 hours before the period ends. Payment is '
              'charged to your store account; manage or cancel it in the '
              'store settings.',
        ),
        key: const Key('membership_auto_renew'),
        textAlign: TextAlign.center,
        style: TT.small.copyWith(fontSize: 12.5),
      ),
    ];
  }

  /// Messages, then restore, manage and the legal links. Restore stays
  /// reachable even when no product loaded (App Review 3.1.1).
  List<Widget> _footer(ProductCatalog? catalog) {
    final failed =
        catalog != null &&
        (catalog.status == ProductCatalogStatus.failed ||
            catalog.status == ProductCatalogStatus.storeUnavailable);
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    return [
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            _error!,
            key: const Key('membership_error'),
            textAlign: TextAlign.center,
            style: TT.body.copyWith(color: TC.ink),
          ),
        ),
      if (_info != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            _info!,
            key: const Key('membership_info'),
            textAlign: TextAlign.center,
            style: TT.body,
          ),
        ),
      const SizedBox(height: 6),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          if (failed)
            TextLink(
              tr('Tekrar dene', 'Try again'),
              key: const Key('membership_retry'),
              onTap: () => setState(_loadCatalog),
            ),
          TextLink(
            _restoring
                ? tr('Geri yükleniyor…', 'Restoring…')
                : tr('Satın alımı geri yükle', 'Restore purchases'),
            key: const Key('membership_restore'),
            onTap: () {
              if (!_restoring) _restore();
            },
          ),
          if (_showManage)
            TextLink(
              tr('Aboneliği yönet', 'Manage subscription'),
              key: const Key('membership_manage_link'),
              onTap: SubscriptionManagement.open,
            ),
          TextLink(
            tr('Gizlilik', 'Privacy'),
            key: const Key('membership_privacy'),
            onTap: () => _open(
              tr(
                'https://vocalart.app/gizlilik.html',
                'https://vocalart.app/privacy.html',
              ),
            ),
          ),
          // No Vocalart terms page exists yet; on iOS Apple's standard
          // licence agreement (EULA) applies to the subscription.
          if (ios)
            TextLink(
              tr('Kullanım koşulları (EULA)', 'Terms of use (EULA)'),
              key: const Key('membership_terms'),
              onTap: () => _open(
                'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
              ),
            ),
        ],
      ),
    ];
  }
}
