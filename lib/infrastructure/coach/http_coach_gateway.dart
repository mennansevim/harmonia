import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../application/coach_service.dart';
import '../../domain/coach/coach_contract.dart';

/// Calls the coach Edge Function (STRAT-03 Faz 4). The app sends only the
/// [CoachInput] payload and the reply language; the function holds the key,
/// the daily quota and the same reply rules. Any non-200 answer throws, and
/// [CoachService] then shows its own text.
class HttpCoachGateway implements CoachGateway {
  HttpCoachGateway({
    required this.functionsUrl,
    required this.accessToken,
    this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// `https://<ref>.supabase.co/functions/v1`.
  final Uri functionsUrl;

  /// The signed-in session's token, or null when signed out.
  final Future<String?> Function() accessToken;

  /// The project's publishable key, sent as `apikey` for the functions
  /// gateway; null in tests.
  final String? apiKey;
  final http.Client _client;

  @override
  Future<Object?> complete(CoachInput input, {required String locale}) async {
    final token = await accessToken();
    if (token == null) throw const CoachUnavailable('signed out');
    final res = await _client.post(
      functionsUrl.replace(path: '${functionsUrl.path}/coach'),
      headers: {
        'authorization': 'Bearer $token',
        'content-type': 'application/json',
        'apikey': ?apiKey,
      },
      body: jsonEncode({'input': input.payload, 'locale': locale}),
    );
    if (res.statusCode != 200) throw CoachUnavailable('${res.statusCode}');
    final body = jsonDecode(res.body);
    return body is Map<String, Object?> ? body['reply'] : null;
  }
}

class CoachUnavailable implements Exception {
  const CoachUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'CoachUnavailable($reason)';
}
