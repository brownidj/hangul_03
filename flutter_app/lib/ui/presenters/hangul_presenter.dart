import 'package:flutter/foundation.dart';

import '../../domain/audio_selection.dart';
import '../../domain/hangul_errors.dart';
import '../../domain/play_mode.dart';
import '../../domain/syllable_catalog.dart';
import '../../infra/consonant_yaml_loader.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/vowel_yaml_loader.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/consonant_controller.dart';
import '../controllers/vertical_vowel_controller.dart';
import '../services/hangul_ui_service.dart';

class HangulPresenter extends ChangeNotifier {
  HangulPresenter({
    required this.verticalVowelController,
    required this.consonantController,
    required this.horizontalVowelController,
    required this.uiService,
    required this.audioSelection,
    required SyllableYamlLoader syllableLoader,
    required ConsonantYamlLoader consonantLoader,
    required VowelYamlLoader vowelLoader,
  }) {
    _syllableLoader = syllableLoader;
    _consonantLoader = consonantLoader;
    _vowelLoader = vowelLoader;
    verticalVowelController.addListener(_onControllerChanged);
    consonantController.addListener(_onControllerChanged);
    horizontalVowelController.addListener(_onControllerChanged);
  }

  final VerticalVowelController verticalVowelController;
  final ConsonantController consonantController;
  final HorizontalVowelController horizontalVowelController;
  final HangulUIService uiService;
  final AudioSelection audioSelection;
  late final SyllableYamlLoader _syllableLoader;
  late final ConsonantYamlLoader _consonantLoader;
  late final VowelYamlLoader _vowelLoader;
  SyllableCatalog? _catalog;
  bool _catalogLoading = false;
  String _hangulGlyph = '';
  String _consonantHintText = '';
  String _vowelHintText = '';
  Map<String, String>? _consonantPronunciations;
  Map<String, String>? _vowelPronunciations;
  bool _pronunciationsLoading = false;
  Accent _accent = Accent.british;

  bool _leadingActive = true;
  bool _verticalVowelActive = false;
  bool _horizontalVowelActive = false;
  bool _terminatingActive = false;
  bool _autoActivatedVerticalVowels = false;
  bool _autoActivatedHorizontalVowels = false;
  _Stage1Panel _stage1Panel = _Stage1Panel.vertical;

  bool get leadingActive => _leadingActive;
  bool get verticalVowelActive => _verticalVowelActive;
  bool get horizontalVowelActive => _horizontalVowelActive;
  bool get terminatingActive => _terminatingActive;

  bool get isLoading =>
      verticalVowelController.state == VerticalVowelLoadState.loading ||
      consonantController.state == ConsonantLoadState.loading ||
      horizontalVowelController.state ==
          HorizontalVowelLoadState.loading ||
      verticalVowelController.state == VerticalVowelLoadState.idle ||
      consonantController.state == ConsonantLoadState.idle ||
      horizontalVowelController.state == HorizontalVowelLoadState.idle;

  bool get hasError =>
      verticalVowelController.state == VerticalVowelLoadState.error ||
      consonantController.state == ConsonantLoadState.error ||
      horizontalVowelController.state == HorizontalVowelLoadState.error;

  String get errorMessage =>
      _mapError(verticalVowelController.error) ??
      _mapError(consonantController.error) ??
      _mapError(horizontalVowelController.error) ??
      'Error';

  String get consonantGlyph => consonantController.currentConsonant;
  String get verticalVowelGlyph => verticalVowelController.currentVowel;
  String get horizontalVowelGlyph =>
      horizontalVowelController.currentVowel;
  String get hangulGlyph => _hangulGlyph;
  String get consonantHintText => _consonantHintText;
  String get vowelHintText => _vowelHintText;
  Accent get accent => _accent;

  bool get playEnabled =>
      _leadingActive || _verticalVowelActive || _horizontalVowelActive;

  void setLeadingActive(bool value) {
    if (_leadingActive == value) {
      return;
    }
    _leadingActive = value;
    notifyListeners();
  }

  void setVerticalVowelActive(bool value) {
    if (_verticalVowelActive == value) {
      return;
    }
    _verticalVowelActive = value;
    notifyListeners();
  }

  void setHorizontalVowelActive(bool value) {
    if (_horizontalVowelActive == value) {
      return;
    }
    _horizontalVowelActive = value;
    notifyListeners();
  }

  void setWpm(int wpm) {
    if (audioSelection.selectedWpm == wpm) {
      return;
    }
    audioSelection.selectedWpm = wpm;
    notifyListeners();
  }

  void setTerminatingActive(bool value) {
    if (_terminatingActive == value) {
      return;
    }
    _terminatingActive = value;
    notifyListeners();
  }

  void setAccent(Accent value) {
    if (_accent == value) {
      return;
    }
    _accent = value;
    _consonantPronunciations = null;
    _vowelPronunciations = null;
    _updatePronunciationHint();
    notifyListeners();
  }

  void onNextConsonant() {
    uiService.onNextConsonant();
  }

  void onPreviousConsonant() {
    uiService.onPreviousConsonant();
  }

  void onNextVerticalVowel() {
    final bool wrapped = uiService.onNextVerticalVowel();
    if (wrapped) {
      _verticalVowelActive = false;
      _horizontalVowelActive = true;
      _stage1Panel = _Stage1Panel.horizontal;
      uiService.resetHorizontalVowelsToFirst();
      notifyListeners();
    }
  }

  void onPreviousVerticalVowel() {
    uiService.onPreviousVerticalVowel();
  }

  void onNextHorizontalVowel() {
    final bool wrapped = uiService.onNextHorizontalVowel();
    if (wrapped) {
      _horizontalVowelActive = false;
      _verticalVowelActive = true;
      _stage1Panel = _Stage1Panel.vertical;
      uiService.resetVerticalVowelsToFirst();
      notifyListeners();
    }
  }

  void onPreviousHorizontalVowel() {
    uiService.onPreviousHorizontalVowel();
  }

  void onPlayTapped() {
    if (!playEnabled) {
      return;
    }
    uiService.onPlayTapped(
      leadingActive: _leadingActive,
      verticalVowelActive: _verticalVowelActive,
      horizontalVowelActive: _horizontalVowelActive,
    );
  }

  void _onControllerChanged() {
    _maybeAutoActivateVowels();
    _updateHangulGlyph();
    _updatePronunciationHint();
    notifyListeners();
  }

  void _updateHangulGlyph() {
    if (_catalog == null) {
      _loadCatalog();
      return;
    }
    final bool vowelActive = _verticalVowelActive || _horizontalVowelActive;
    final PlayMode mode = resolvePlayMode(
      leadingActive: _leadingActive,
      vowelActive: vowelActive,
    );
    if (mode == PlayMode.syllable) {
      final String vowel = _horizontalVowelActive
          ? horizontalVowelController.currentVowel
          : verticalVowelController.currentVowel;
      _hangulGlyph = _catalog!.glyphFor(
            consonant: consonantController.currentConsonant,
            vowel: vowel,
          ) ??
          '';
      return;
    }
    if (mode == PlayMode.leadingOnly) {
      _hangulGlyph = consonantController.currentConsonant;
      return;
    }
    if (mode == PlayMode.vowelOnly) {
      _hangulGlyph = _horizontalVowelActive
          ? horizontalVowelController.currentVowel
          : verticalVowelController.currentVowel;
      return;
    }
    _hangulGlyph = '';
  }

  void _updatePronunciationHint() {
    if (_consonantPronunciations == null ||
        _vowelPronunciations == null) {
      _loadPronunciations();
      return;
    }
    _consonantHintText = '';
    _vowelHintText = '';
    if (_leadingActive) {
      final String consonant = consonantController.currentConsonant;
      final String? consonantHint = _consonantPronunciations![consonant];
      if (consonantHint != null && consonantHint.isNotEmpty) {
        _consonantHintText =
            '$consonant: ${_formatHint(consonantHint)}';
      }
    }
    final bool vowelActive = _verticalVowelActive || _horizontalVowelActive;
    if (vowelActive) {
      final String vowel = _horizontalVowelActive
          ? horizontalVowelController.currentVowel
          : verticalVowelController.currentVowel;
      final String? vowelHint = _vowelPronunciations![vowel];
      if (vowelHint != null && vowelHint.isNotEmpty) {
        _vowelHintText = '$vowel: ${_formatHint(vowelHint)}';
      }
    }
  }

  String _formatHint(String hint) {
    String normalized = hint.trim();
    if (normalized.endsWith('.')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    normalized = normalized.replaceAll("'", '');
    if (normalized.startsWith('as in ')) {
      return normalized;
    }
    final int idx = normalized.indexOf('as in ');
    if (idx >= 0) {
      return normalized.substring(idx);
    }
    return 'as in $normalized';
  }

  Future<void> _loadCatalog() async {
    if (_catalogLoading) {
      return;
    }
    _catalogLoading = true;
    try {
      _catalog = await _syllableLoader.loadCatalog();
      _updateHangulGlyph();
      notifyListeners();
    } catch (_) {
      _catalog = null;
    } finally {
      _catalogLoading = false;
    }
  }

  Future<void> _loadPronunciations() async {
    if (_pronunciationsLoading) {
      return;
    }
    _pronunciationsLoading = true;
    try {
      final results = await Future.wait([
        _consonantLoader.loadConsonantPronunciations(_accent.key),
        _vowelLoader.loadVowelPronunciations(_accent.key),
      ]);
      _consonantPronunciations = results[0] as Map<String, String>;
      _vowelPronunciations = results[1] as Map<String, String>;
      _updatePronunciationHint();
      notifyListeners();
    } catch (_) {
      _consonantPronunciations = null;
      _vowelPronunciations = null;
    } finally {
      _pronunciationsLoading = false;
    }
  }


  void _maybeAutoActivateVowels() {
    if (!_autoActivatedVerticalVowels &&
        verticalVowelController.state == VerticalVowelLoadState.ready) {
      _verticalVowelActive = verticalVowelController.hasVowels;
      if (_verticalVowelActive) {
        _horizontalVowelActive = false;
        _stage1Panel = _Stage1Panel.vertical;
      }
      _autoActivatedVerticalVowels = true;
    }
    if (!_autoActivatedHorizontalVowels &&
        horizontalVowelController.state == HorizontalVowelLoadState.ready) {
      _horizontalVowelActive = false;
      _autoActivatedHorizontalVowels = true;
    }
  }

  void onNextStage1() {
    if (_stage1Panel == _Stage1Panel.vertical) {
      onNextVerticalVowel();
    } else {
      onNextHorizontalVowel();
    }
  }

  void onPreviousStage1() {
    if (_stage1Panel == _Stage1Panel.vertical) {
      final bool wrapped = uiService.onPreviousVerticalVowel();
      if (wrapped) {
        _verticalVowelActive = false;
        _horizontalVowelActive = true;
        _stage1Panel = _Stage1Panel.horizontal;
        uiService.resetHorizontalVowelsToLast();
        notifyListeners();
      }
    } else {
      final bool wrapped = uiService.onPreviousHorizontalVowel();
      if (wrapped) {
        _horizontalVowelActive = false;
        _verticalVowelActive = true;
        _stage1Panel = _Stage1Panel.vertical;
        uiService.resetVerticalVowelsToLast();
        notifyListeners();
      }
    }
  }

  String? _mapError(HangulError? error) {
    if (error == null) {
      return null;
    }
    switch (error.code) {
      case HangulErrorCode.assetMissing:
        return 'Missing audio or data asset.';
      case HangulErrorCode.invalidFormat:
        return 'Invalid data format.';
      case HangulErrorCode.emptyDataset:
        return 'No data available.';
      case HangulErrorCode.unknown:
        return 'Unexpected error.';
    }
  }

  @override
  void dispose() {
    verticalVowelController.removeListener(_onControllerChanged);
    consonantController.removeListener(_onControllerChanged);
    horizontalVowelController.removeListener(_onControllerChanged);
    super.dispose();
  }
}

enum _Stage1Panel {
  vertical,
  horizontal,
}

enum Accent {
  british('british'),
  australian('australian'),
  american('american');

  const Accent(this.key);

  final String key;
}
