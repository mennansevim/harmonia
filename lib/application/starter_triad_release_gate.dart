import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../infrastructure/audio/reviewed_chord_bank_loader.dart';

/// A declaration supplied by the release owner after out-of-band verification.
/// The application cannot authenticate a human approval from the reference.
typedef StarterTriadApproval = ({String packetFingerprint, String reference});

enum StarterTriadAccess { unavailable, optionalPractice, requiredPractice }

/// Canonical digest of the byte-checked packet's metadata, including all
/// recording digests. Harmless manifest row reordering does not change it.
String starterTriadPacketFingerprint(VerifiedStarterTriadPacket packet) {
  final manifest = packet.manifest;
  final rows = [...manifest.recordings]
    ..sort((a, b) => a.relativePath.compareTo(b.relativePath));
  return sha256
      .convert(
        utf8.encode(
          jsonEncode({
            ...manifest.toJson(),
            'recordings': rows.map((row) => row.toJson()).toList(),
          }),
        ),
      )
      .toString();
}

/// K2a/K2b preparation only; currently not called by a product route.
/// A passed level is never made conditional on new chord practice. Existing
/// learner profiles are treated as optional, even for a not-yet-passed level.
StarterTriadAccess starterTriadAccess({
  VerifiedStarterTriadPacket? packet,
  StarterTriadApproval? distribution,
  StarterTriadApproval? educator,
  required bool newProfileAtRelease,
  required bool levelAlreadyPassed,
}) {
  if (packet == null || distribution == null || educator == null) {
    return StarterTriadAccess.unavailable;
  }
  final fingerprint = starterTriadPacketFingerprint(packet);
  bool matches(StarterTriadApproval approval) =>
      approval.packetFingerprint == fingerprint &&
      approval.reference.trim().isNotEmpty;
  if (!matches(distribution) || !matches(educator)) {
    return StarterTriadAccess.unavailable;
  }
  return newProfileAtRelease && !levelAlreadyPassed
      ? StarterTriadAccess.requiredPractice
      : StarterTriadAccess.optionalPractice;
}
