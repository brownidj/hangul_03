import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';

void main() {
  final bool enabled = Platform.environment['RUN_LIVE_TTS_TEST'] == '1';
  final String endpoint = Platform.environment['TTS_LIVE_ENDPOINT'] ??
      'https://us-central1-hangul-say-it.cloudfunctions.net/tts';

  test(
    'live backend synthesizes audio bytes',
    () async {
      final client = TtsBackendClient(endpoint: endpoint);
      addTearDown(client.dispose);
      final bytes = await client.synthesize(text: '가', wpm: 120);
      expect(bytes, isNotEmpty);
      expect(bytes.length, greaterThan(128));
    },
    skip: !enabled,
  );
}
