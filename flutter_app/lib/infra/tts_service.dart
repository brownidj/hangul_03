import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  Future<void> speak(String text) async {
    await _tts.setLanguage('ko-KR');
    await _tts.speak(text);
  }

  Future<void> dispose() async {
    await _tts.stop();
  }
}
