import 'dart:convert';
import 'dart:io';

import '../../application/starter_triad_release_gate.dart';

/// Reads declared references, not proof of authorization. No writer or
/// production configuration is provided.
class StarterTriadApprovalReader {
  const StarterTriadApprovalReader();

  static const fileName = 'starter_triad_approvals.json';
  static const maxBytes = 4096;
  static final _digest = RegExp(r'^[a-f0-9]{64}$');
  static final _reference = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._:/-]{0,255}$');

  static ({StarterTriadApproval distribution, StarterTriadApproval educator})
  decode(List<int> bytes) {
    const invalid = FormatException(
      'Invalid starter triad approval declaration',
    );
    if (bytes.length > maxBytes) throw invalid;
    try {
      final data = jsonDecode(utf8.decode(bytes));
      if (data is! Map ||
          data.length != 3 ||
          data['schemaVersion'] is! int ||
          data['schemaVersion'] != 1 ||
          !data.containsKey('distribution') ||
          !data.containsKey('educator')) {
        throw invalid;
      }
      StarterTriadApproval approval(Object? raw) {
        if (raw is! Map || raw.length != 2) throw invalid;
        final fingerprint = raw['packetFingerprint'];
        final reference = raw['reference'];
        if (fingerprint is! String ||
            !_digest.hasMatch(fingerprint) ||
            reference is! String ||
            !_reference.hasMatch(reference)) {
          throw invalid;
        }
        return (packetFingerprint: fingerprint, reference: reference);
      }

      return (
        distribution: approval(data['distribution']),
        educator: approval(data['educator']),
      );
    } on FormatException {
      // Never include source excerpts from the private declaration.
      throw invalid;
    }
  }

  Future<({StarterTriadApproval distribution, StarterTriadApproval educator})>
  read(Directory root) async {
    final directory = await root.resolveSymbolicLinks();
    final file = File('$directory/$fileName');
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException(
        'Missing or unsafe starter triad declaration',
      );
    }
    final handle = await file.open();
    try {
      return decode(await handle.read(maxBytes + 1));
    } finally {
      await handle.close();
    }
  }
}
