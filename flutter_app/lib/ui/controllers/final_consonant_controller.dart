import 'package:flutter/foundation.dart';

import '../../domain/glyph_cycle.dart';
import '../../domain/hangul_errors.dart';
import '../../infra/final_yaml_loader.dart';

enum FinalConsonantLoadState {
  idle,
  loading,
  ready,
  error,
}

class FinalConsonantController extends ChangeNotifier {
  FinalConsonantController({required FinalYamlLoader loader})
      : _loader = loader;

  final FinalYamlLoader _loader;
  GlyphCycle? _cycle;
  FinalConsonantLoadState _state = FinalConsonantLoadState.idle;
  HangulError? _error;

  FinalConsonantLoadState get state => _state;
  HangulError? get error => _error;
  String get currentFinalConsonant => _cycle?.current ?? '';
  List<String> get finalConsonants => _cycle?.glyphs ?? const [];

  Future<void> loadBatchimBasics() async {
    _state = FinalConsonantLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      final List<String> finals = await _loader.loadBatchimBasicsFinals();
      _cycle = GlyphCycle(finals);
      _state = FinalConsonantLoadState.ready;
      notifyListeners();
    } on HangulError catch (error) {
      _state = FinalConsonantLoadState.error;
      _error = error;
      notifyListeners();
    } catch (error) {
      _state = FinalConsonantLoadState.error;
      _error = HangulError(
        HangulErrorCode.unknown,
        'Failed to load final consonants.',
        cause: error,
      );
      notifyListeners();
    }
  }

  void clear() {
    if (_state == FinalConsonantLoadState.idle &&
        (_cycle == null || _cycle!.glyphs.isEmpty)) {
      return;
    }
    _cycle = null;
    _state = FinalConsonantLoadState.idle;
    _error = null;
    notifyListeners();
  }

  void next() {
    if (_state != FinalConsonantLoadState.ready || _cycle == null) {
      return;
    }
    _cycle!.next();
    notifyListeners();
  }

  void previous() {
    if (_state != FinalConsonantLoadState.ready || _cycle == null) {
      return;
    }
    _cycle!.previous();
    notifyListeners();
  }
}
