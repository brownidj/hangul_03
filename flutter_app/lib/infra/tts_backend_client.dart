import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/hangul_errors.dart';

class TtsBackendClient {
  TtsBackendClient({
    required this.endpoint,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String endpoint;
  final http.Client _client;

  Future<Uint8List> synthesize({
    required String text,
    int wpm = 120,
  }) async {
    final Uri uri = Uri.parse(endpoint);
    final String escapedText = text.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
    final response = await _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: '{"text":"$escapedText","wpm":$wpm}',
    );

    if (response.statusCode != 200) {
      throw HangulError(
        HangulErrorCode.unknown,
        'TTS backend error (${response.statusCode}).',
      );
    }

    return response.bodyBytes;
  }

  void dispose() {
    _client.close();
  }
}
