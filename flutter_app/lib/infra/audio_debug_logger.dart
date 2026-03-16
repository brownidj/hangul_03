import 'package:flutter/foundation.dart';

import 'audio_debug_flags.dart';

class AudioDebugLogger {
  const AudioDebugLogger();

  void asset(String assetPath) {
    _log('Audio asset: $assetPath');
  }

  void cache(String filePath) {
    _log('Audio cache: $filePath');
  }

  void backend(String glyph, int wpm) {
    _log('Audio backend: $glyph at ${wpm}wpm');
  }

  void _log(String message) {
    if (!kDebugMode || !AudioDebugFlags.logsEnabled) {
      return;
    }
    debugPrint(message);
  }
}
