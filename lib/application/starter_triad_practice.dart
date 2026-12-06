import 'dart:math';
import 'dart:typed_data';

import '../domain/perception/starter_triad_round.dart';
import '../infrastructure/audio/reviewed_chord_bank_loader.dart';

/// Binds a question plan to already byte-checked private QA audio. This does
/// not open a player, infer physical playback, or write exercise progress.
class StarterTriadPractice {
  StarterTriadPractice._(this.round, this._packet);

  factory StarterTriadPractice.forPrivateQa({
    required StarterTriadLevel level,
    required VerifiedStarterTriadPacket packet,
    required Random random,
  }) => StarterTriadPractice._(
    StarterTriadRound.plan(
      level: level,
      manifest: packet.manifest,
      random: random,
    ),
    packet,
  );

  final StarterTriadRound round;
  final VerifiedStarterTriadPacket _packet;

  /// Returns a defensive copy of the exact verified take. An invalid index
  /// fails rather than substituting a tone or another recorded take.
  Uint8List wavForQuestion(int index) {
    final id = round.questions[index].recordingId;
    final take = _packet.recordingFor(id);
    if (take == null) throw StateError('Missing verified take');
    return take.bytes;
  }
}
