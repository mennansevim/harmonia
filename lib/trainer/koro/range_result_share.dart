import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/lang.dart';
import '../domain/music.dart';
import '../ui/kit.dart';
import '../ui/range_dial.dart';

/// Privacy-minimized, deterministic data shown on the public range card.
///
/// It deliberately has no learner name, account/device identifier, voice
/// type, percentile or cohort claim. Those values are either personal or not
/// established by the range test.
class RangeShareSnapshot {
  RangeShareSnapshot({
    required this.lowMidi,
    required this.highMidi,
    required this.matchScore,
  }) {
    if (lowMidi < 0 || highMidi > 127 || lowMidi >= highMidi) {
      throw ArgumentError('A shareable range needs two ordered MIDI notes');
    }
    if (matchScore < 0 || matchScore > 100) {
      throw ArgumentError.value(matchScore, 'matchScore', 'must be 0–100');
    }
  }

  final int lowMidi;
  final int highMidi;
  final int matchScore;

  int get semitones => highMidi - lowMidi;
}

enum RangeAppLinkVerification { unverified, verified }

/// Deployment evidence for the public range route.
///
/// A URL becomes publishable only after both platform association files were
/// checked outside the app. The current product has no such evidence, so the
/// production caller passes no value and the card remains link/QR-free.
class RangeAppLinkEvidence {
  RangeAppLinkEvidence({
    required String url,
    required this.verification,
    this.associationReference,
  }) : uri = Uri.parse(url) {
    if (verification == RangeAppLinkVerification.verified) {
      if (uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty ||
          uri.path != '/range' ||
          uri.hasQuery ||
          uri.hasFragment ||
          (associationReference?.trim().isEmpty ?? true)) {
        throw ArgumentError(
          'A verified range link needs HTTPS /range, no URL payload, and an association reference',
        );
      }
    }
  }

  final Uri uri;
  final RangeAppLinkVerification verification;

  /// Operator-owned reference to successful AASA + assetlinks verification.
  /// It is evidence metadata and is never printed on the public card.
  final String? associationReference;

  Uri? get publishableUri =>
      verification == RangeAppLinkVerification.verified ? uri : null;
}

/// Compile-time deployment adapter. Invalid or incomplete association
/// configuration fails closed and publishes neither a URL nor a QR code.
RangeAppLinkEvidence? configuredRangeAppLink() =>
    resolveRangeAppLinkConfiguration(
      url: const String.fromEnvironment('RANGE_APP_LINK'),
      associationVerified: const bool.fromEnvironment(
        'RANGE_APP_LINK_ASSOCIATION_VERIFIED',
      ),
      associationReference: const String.fromEnvironment(
        'RANGE_APP_LINK_ASSOCIATION_REFERENCE',
      ),
    );

@visibleForTesting
RangeAppLinkEvidence? resolveRangeAppLinkConfiguration({
  required String url,
  required bool associationVerified,
  required String associationReference,
}) {
  if (url.trim().isEmpty) return null;
  try {
    return RangeAppLinkEvidence(
      url: url,
      verification: associationVerified
          ? RangeAppLinkVerification.verified
          : RangeAppLinkVerification.unverified,
      associationReference: associationReference,
    );
  } on FormatException {
    return null;
  } on ArgumentError {
    return null;
  }
}

String rangeShareText(
  RangeShareSnapshot result,
  NoteNotation notation, {
  RangeAppLinkEvidence? appLink,
}) {
  final low = PitchClass.midiName(result.lowMidi, notation);
  final high = PitchClass.midiName(result.highMidi, notation);
  final body = tr(
    'Vocalart ses aralığı sonucum: $low – $high '
        '(${result.semitones} yarım ses). Bu ölçülen aralıktır; ses tipi değildir.',
    'My Vocalart vocal range: $low – $high '
        '(${result.semitones} semitones). This is a measured range, not a voice type.',
  );
  final link = appLink?.publishableUri;
  return link == null ? body : '$body\n$link';
}

typedef RangeCardSharer = Future<void> Function(String text, Uint8List? png);

@visibleForTesting
RangeCardSharer? debugRangeCardSharer;

Future<void> _shareRangeCard(String text, Uint8List? png) async {
  if (debugRangeCardSharer != null) {
    await debugRangeCardSharer!(text, png);
    return;
  }
  if (png == null) {
    await SharePlus.instance.share(ShareParams(text: text));
    return;
  }
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/vocalart-range.png');
  await file.writeAsBytes(png, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      files: [XFile(file.path, mimeType: 'image/png')],
    ),
  );
}

/// A 9:16 result preview. The OS share sheet opens only after the explicit
/// button press; merely viewing the result never sends or uploads anything.
class RangeResultShareSheet extends StatefulWidget {
  const RangeResultShareSheet({
    super.key,
    required this.result,
    required this.notation,
    this.onShareRequested,
    this.appLink,
  });

  final RangeShareSnapshot result;
  final NoteNotation notation;
  final RangeAppLinkEvidence? appLink;

  /// Records intent, not delivery: share-sheet completion does not prove that
  /// another app received or published the card.
  final VoidCallback? onShareRequested;

  @override
  State<RangeResultShareSheet> createState() => _RangeResultShareSheetState();
}

class _RangeResultShareSheetState extends State<RangeResultShareSheet> {
  final _card = GlobalKey();
  var _busy = false;

  Future<Uint8List?> _png() async {
    try {
      final boundary =
          _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 6);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } catch (_) {
      // Text remains a safe fallback when the platform cannot rasterize.
      return null;
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      widget.onShareRequested?.call();
      await _shareRangeCard(
        rangeShareText(widget.result, widget.notation, appLink: widget.appLink),
        await _png(),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final low = PitchClass.midiName(widget.result.lowMidi, widget.notation);
    final high = PitchClass.midiName(widget.result.highMidi, widget.notation);
    final appLink = widget.appLink?.publishableUri;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: RepaintBoundary(
            key: _card,
            child: Container(
              key: const Key('range_public_card'),
              width: 180,
              height: 320,
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
              decoration: BoxDecoration(
                color: TC.hero,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Text('Vocalart', style: TT.title.copyWith(color: TC.onHero)),
                  const Spacer(),
                  RangeDial(
                    low: widget.result.lowMidi,
                    high: widget.result.highMidi,
                    notation: widget.notation,
                    size: appLink == null ? 142 : 96,
                    dark: true,
                    center: Text(
                      '$low – $high',
                      textAlign: TextAlign.center,
                      style: TT.title.copyWith(color: TC.onHero),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    tr(
                      '${widget.result.semitones} yarım ses · eşleme göstergesi ${widget.result.matchScore}/100',
                      '${widget.result.semitones} semitones · match indicator ${widget.result.matchScore}/100',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: TC.onHero,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    tr(
                      'Ölçülen aralık · ses tipi veya yetenek değil',
                      'Measured range · not voice type or ability',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: TC.heroMuted, fontSize: 9.5),
                  ),
                  if (appLink != null) ...[
                    const SizedBox(height: 7),
                    Semantics(
                      label: tr(
                        'Vocalart ses aralığı bağlantısı QR kodu',
                        'QR code for the Vocalart vocal range link',
                      ),
                      image: true,
                      child: Container(
                        key: const Key('range_public_qr'),
                        padding: const EdgeInsets.all(2),
                        color: TC.onHero,
                        child: ExcludeSemantics(
                          child: QrImageView(
                            data: appLink.toString(),
                            size: 42,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            'Kart adını, hesabını veya kaydını içermez. Yüzdelik gösterilmez; karşılaştırılabilir kullanıcı verisi henüz yok.',
            'The card contains no name, account or recording. No percentile is shown because comparable user data is not available yet.',
          ),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(color: TC.muted),
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const Key('range_public_share'),
          label: tr('Kartı paylaş', 'Share card'),
          icon: Ic.share2,
          busy: _busy,
          onPressed: _busy ? null : _share,
        ),
      ],
    );
  }
}
