import 'dart:io';

import 'package:flutter/services.dart';

/// Resolves the native pilot-only directory on demand. There is deliberately
/// no fallback to the regular app directory when native setup fails.
Future<Directory> resolveReviewPilotMobileDirectory() =>
    _resolvePrivate('getPrivateDirectory');

/// The kept-takes folder (P3): iOS Application Support excluded from
/// backup, Android `noBackupFilesDir`. No fallback either: a take that
/// cannot stay out of backups is not kept.
Future<Directory> resolveKeptTakesMobileDirectory() =>
    _resolvePrivate('getKeptTakesDirectory');

Future<Directory> _resolvePrivate(String method) async {
  const channel = MethodChannel('vocalart/review_pilot_storage');
  final path = await channel.invokeMethod<String>(method);
  if (path == null || !path.startsWith('/') || path == '/') {
    throw StateError('Private pilot storage unavailable');
  }
  final directory = Directory(path);
  if (!await directory.exists()) {
    throw StateError('Private pilot storage unavailable');
  }
  return directory;
}
