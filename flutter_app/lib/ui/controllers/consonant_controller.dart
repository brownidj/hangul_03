import 'package:flutter/foundation.dart';

import '../../domain/glyph_cycle.dart';
import '../../domain/hangul_errors.dart';
import '../../infra/consonant_yaml_loader.dart';

enum ConsonantLoadState {
  idle,
  loading,
  ready,
  error,
}

class ConsonantController extends ChangeNotifier {
  ConsonantController({required ConsonantYamlLoader loader}) : _loader = loader;

  final ConsonantYamlLoader _loader;
  List<String> _teachingStages = const ['base'];
  GlyphCycle? _cycle;
  ConsonantLoadState _state = ConsonantLoadState.idle;
  HangulError? _error;

  ConsonantLoadState get state => _state;
  HangulError? get error => _error;
  String get currentConsonant => _cycle?.current ?? '';
  List<String> get consonants => _cycle?.glyphs ?? const [];

  Future<void> load() async {
    return _loadForTeachingStages(_teachingStages);
  }

  Future<void> loadForTeachingStages(List<String> teachingStages) async {
    _teachingStages = teachingStages;
    return _loadForTeachingStages(_teachingStages);
  }

  Future<void> _loadForTeachingStages(List<String> teachingStages) async {
    _state = ConsonantLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      final List<String> baseConsonants =
          await _loader.loadConsonantsForTeachingStages(teachingStages);
      _cycle = GlyphCycle(baseConsonants);
      _state = ConsonantLoadState.ready;
      notifyListeners();
    } on HangulError catch (error) {
      _state = ConsonantLoadState.error;
      _error = error;
      notifyListeners();
    } catch (error) {
      _state = ConsonantLoadState.error;
      _error = HangulError(
        HangulErrorCode.unknown,
        'Failed to load consonants.',
        cause: error,
      );
      notifyListeners();
    }
  }

  void next() {
    if (_state != ConsonantLoadState.ready || _cycle == null) {
      return;
    }
    _cycle!.next();
    notifyListeners();
  }

  void previous() {
    if (_state != ConsonantLoadState.ready || _cycle == null) {
      return;
    }
    _cycle!.previous();
    notifyListeners();
  }
}
