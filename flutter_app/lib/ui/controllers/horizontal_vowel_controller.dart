import 'package:flutter/foundation.dart';

import '../../domain/glyph_cycle.dart';
import '../../domain/hangul_errors.dart';
import '../../infra/vowel_yaml_loader.dart';

enum HorizontalVowelLoadState {
  idle,
  loading,
  ready,
  error,
}

class HorizontalVowelController extends ChangeNotifier {
  HorizontalVowelController({
    required VowelYamlLoader loader,
    List<int>? teachingStages,
    int? teachingStage,
  })  : _loader = loader,
        _teachingStages = teachingStages ??
            (teachingStage != null ? [teachingStage] : const [1]);

  final VowelYamlLoader _loader;
  List<int> _teachingStages;
  GlyphCycle? _cycle;
  HorizontalVowelLoadState _state = HorizontalVowelLoadState.idle;
  HangulError? _error;

  HorizontalVowelLoadState get state => _state;
  HangulError? get error => _error;
  String get currentVowel => _cycle?.current ?? '';
  List<String> get vowels => _cycle?.glyphs ?? const [];
  bool get hasVowels => _cycle?.glyphs.isNotEmpty ?? false;

  Future<void> load() async {
    _state = HorizontalVowelLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      final List<String> stageVowels =
          await _loader.loadVowelsByTeachingStagesAndOrientation(
        _teachingStages,
        'horizontal',
      );
      _cycle = GlyphCycle(stageVowels);
      if (kDebugMode) {
        debugPrint('Horizontal vowels: $stageVowels');
      }
      _state = HorizontalVowelLoadState.ready;
      notifyListeners();
    } on HangulError catch (error) {
      _state = HorizontalVowelLoadState.error;
      _error = error;
      notifyListeners();
    } catch (error) {
      _state = HorizontalVowelLoadState.error;
      _error = HangulError(
        HangulErrorCode.unknown,
        'Failed to load horizontal vowels.',
        cause: error,
      );
      notifyListeners();
    }
  }

  Future<void> loadForStages(List<int> stages) async {
    _teachingStages = stages;
    await load();
  }

  bool next() {
    if (_state != HorizontalVowelLoadState.ready || _cycle == null) {
      return false;
    }
    final bool wrapped = _cycle!.next();
    notifyListeners();
    return wrapped;
  }

  bool previous() {
    if (_state != HorizontalVowelLoadState.ready || _cycle == null) {
      return false;
    }
    final bool wrapped = _cycle!.previous();
    notifyListeners();
    return wrapped;
  }

  void resetToFirst() {
    if (_state != HorizontalVowelLoadState.ready || _cycle == null) {
      return;
    }
    _cycle!.resetToFirst();
    notifyListeners();
  }

  void resetToLast() {
    if (_state != HorizontalVowelLoadState.ready || _cycle == null) {
      return;
    }
    _cycle!.resetToLast();
    notifyListeners();
  }
}
