import 'package:flutter/foundation.dart';

class AudioDebugLogger {
  const AudioDebugLogger();

  void asset(String assetPath) {
    debugPrint('Audio asset: $assetPath');
  }

  void cache(String filePath) {
    debugPrint('Audio cache: $filePath');
  }

  void backend(String glyph, int wpm) {
    debugPrint('Audio backend: $glyph at ${wpm}wpm');
  }
}
