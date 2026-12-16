import 'dart:convert';
import 'dart:io';

import 'package:resonia/application/starter_triad_release_gate.dart';
import 'package:resonia/domain/audio/starter_triad_recording_plan.dart';
import 'package:resonia/infrastructure/audio/reviewed_chord_bank_loader.dart';
import 'package:resonia/infrastructure/audio/reviewed_chord_recording_loader.dart';
import 'package:resonia/infrastructure/audio/starter_triad_approval_reader.dart';

/// True means declarations match the byte-checked packet, not that the
/// referred permissions or educator decision were independently verified.
Future<bool> checkStarterTriadReferences(Directory root) async {
  final packet = await ReviewedChordBankLoader(
    root: root,
  ).loadStarterTriadsForPrivateQa();
  final approvals = await const StarterTriadApprovalReader().read(root);
  return starterTriadAccess(
        packet: packet,
        distribution: approvals.distribution,
        educator: approvals.educator,
        newProfileAtRelease: false,
        levelAlreadyPassed: false,
      ) !=
      StarterTriadAccess.unavailable;
}

/// A preparation report, deliberately not a reviewed manifest.
Future<Map<String, Object?>> inventoryStarterTriads(Directory root) async {
  final loader = ReviewedChordRecordingLoader(root: root);
  final rows = <Map<String, Object?>>[];
  final byHash = <String, List<Map<String, Object?>>>{};
  for (final target in starterTriadTargets.entries) {
    final row = <String, Object?>{
      'expectedPath': target.key,
      'plannedMidi': target.value,
    };
    rows.add(row);
    try {
      final observed = await loader.inspectUnreviewedWav(target.key);
      final header = observed.header;
      final durationMs = header.sampleFrames * 1000 / header.sampleRateHz;
      row.addAll({
        'status':
            header.sampleRateHz == 48000 &&
                header.channels == 1 &&
                durationMs >= 100 &&
                durationMs <= 10000
            ? 'inspected'
            : 'formatMismatch',
        'observedSha256': observed.sha256,
        'sampleRateHz': header.sampleRateHz,
        'channels': header.channels,
        'sampleFrames': header.sampleFrames,
      });
      byHash.putIfAbsent(observed.sha256, () => []).add(row);
    } on ChordRecordingLoadException catch (error) {
      row['status'] = error.failure.name;
    }
  }
  for (final duplicates in byHash.values.where((group) => group.length > 1)) {
    for (final row in duplicates) {
      row['duplicateContent'] = true;
    }
  }
  return {
    'kind': 'unreviewed_starter_triad_inventory',
    'required': rows.length,
    'technicalCandidates': rows
        .where(
          (row) =>
              row['status'] == 'inspected' && row['duplicateContent'] != true,
        )
        .length,
    'takes': rows,
  };
}

Future<void> main(List<String> args) async {
  final inventory = args.length == 2 && args.first == '--inventory';
  final fingerprint = args.length == 2 && args.first == '--fingerprint';
  final references = args.length == 2 && args.first == '--check-references';
  if ((!inventory && !fingerprint && !references && args.length != 1) ||
      args.last.startsWith('--')) {
    stderr.writeln(
      'Usage: dart tool/benchmark/starter_triad_preflight.dart '
      '[--inventory|--fingerprint|--check-references] PRIVATE_ROOT',
    );
    exitCode = 64;
    return;
  }
  try {
    if (references) {
      if (await checkStarterTriadReferences(Directory(args.last))) {
        stdout.writeln(
          'Declared references match the technical packet; '
          'human approvals were not verified.',
        );
      } else {
        stderr.writeln('Declared references do not match the packet.');
        exitCode = 65;
      }
      return;
    }
    if (fingerprint) {
      final packet = await ReviewedChordBankLoader(
        root: Directory(args.last),
      ).loadStarterTriadsForPrivateQa();
      stdout.writeln(starterTriadPacketFingerprint(packet));
      return;
    }
    if (inventory) {
      final report = await inventoryStarterTriads(Directory(args.last));
      stdout.writeln(const JsonEncoder.withIndent('  ').convert(report));
      return;
    }
    await ReviewedChordBankLoader(
      root: Directory(args.single),
    ).preflightStarterTriads();
    stdout.writeln(
      'Technical preflight passed: 16 S8–S9 recordings. '
      'Rights, source, listening and educator approval were not verified.',
    );
  } on ChordBankLoadException catch (error) {
    stderr.writeln(error);
    exitCode = 65;
  } on FormatException {
    stderr.writeln('Missing or invalid private approval declaration.');
    exitCode = 65;
  } on FileSystemException {
    stderr.writeln('Could not read the private S8–S9 packet.');
    exitCode = 66;
  }
}
