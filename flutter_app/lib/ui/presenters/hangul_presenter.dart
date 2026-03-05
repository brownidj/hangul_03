import 'package:flutter/foundation.dart';

import '../../domain/audio_selection.dart';
import '../../domain/accent.dart';
import '../../domain/hangul_errors.dart';
import '../../domain/play_mode.dart';
import '../../domain/syllable_catalog.dart';
import '../../domain/teaching_stage.dart';
import '../../infra/consonant_yaml_loader.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/settings_store.dart';
import '../../infra/vowel_yaml_loader.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/consonant_controller.dart';
import '../controllers/pronunciation_hint_controller.dart';
import '../controllers/stage_navigation_state.dart';
import '../controllers/stage_controller.dart';
import '../controllers/vertical_vowel_controller.dart';
import '../services/hangul_ui_service.dart';
import '../control_scope.dart';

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
    required SettingsStore settingsStore,
  }) {
    _syllableLoader = syllableLoader;
    _settingsStore = settingsStore;
    _pronunciationHintController = PronunciationHintController(
      consonantLoader: consonantLoader,
      vowelLoader: vowelLoader,
    );
    _pronunciationHintController.addListener(_onPronunciationHintChanged);
    _stageController.addListener(_onStageChanged);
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
  late final SettingsStore _settingsStore;
  late final PronunciationHintController _pronunciationHintController;
  final StageController _stageController = StageController(
    stages: const [
      TeachingStage(name: "Let's start!", teachingStages: [1]),
      TeachingStage(name: 'More stems', teachingStages: [1, 2]),
    ],
  );
  SyllableCatalog? _catalog;
  bool _catalogLoading = false;
  String _hangulGlyph = '';
  final StageNavigationState _stageNav = StageNavigationState();

  bool _leadingActive = true;
  bool _terminatingActive = false;
  ControlScope _controlScope = ControlScope.vowel;
  bool _suppressConsonantReset = false;
  bool _leadingAnchorSelected = false;
  bool _verticalVowelAnchorSelected = false;
  bool _horizontalVowelAnchorSelected = false;

  bool get leadingActive => _leadingActive;
  bool get verticalVowelActive => _stageNav.verticalVowelActive;
  bool get horizontalVowelActive => _stageNav.horizontalVowelActive;
  bool get terminatingActive => _terminatingActive;
  bool get leadingAnchorSelected => _leadingAnchorSelected;
  bool get verticalVowelAnchorSelected => _verticalVowelAnchorSelected;
  bool get horizontalVowelAnchorSelected => _horizontalVowelAnchorSelected;

  bool get isLoading =>
      verticalVowelController.state == VerticalVowelLoadState.loading ||
      consonantController.state == ConsonantLoadState.loading ||
      horizontalVowelController.state == HorizontalVowelLoadState.loading ||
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
  String get horizontalVowelGlyph => horizontalVowelController.currentVowel;
  String get hangulGlyph => _hangulGlyph;
  String get consonantHintText =>
      _pronunciationHintController.consonantHintText;
  String get vowelHintText => _pronunciationHintController.vowelHintText;
  Accent get accent => _pronunciationHintController.accent;
  ControlScope get controlScope => _controlScope;
  bool get stage1NavEnabled => _stageNav.stage1NavEnabled;
  bool get playHasBeenClicked => _stageNav.playHasBeenClicked;
  int get wpm => audioSelection.selectedWpm;
  String get stageName => _stageController.stageName;
  bool get stagePreviousEnabled => _stageController.hasPrevious;
  bool get stageNextEnabled => _stageController.hasNext;

  bool get playEnabled =>
      _leadingActive ||
      _stageNav.verticalVowelActive ||
      _stageNav.horizontalVowelActive;

  void setLeadingActive(bool value) {
    if (_leadingActive == value) {
      return;
    }
    _leadingActive = value;
    notifyListeners();
  }

  void setVerticalVowelActive(bool value) {
    if (_stageNav.verticalVowelActive == value) {
      return;
    }
    _stageNav.verticalVowelActive = value;
    notifyListeners();
  }

  void setHorizontalVowelActive(bool value) {
    if (_stageNav.horizontalVowelActive == value) {
      return;
    }
    _stageNav.horizontalVowelActive = value;
    notifyListeners();
  }

  void toggleLeadingAnchor() {
    final bool next = !_leadingAnchorSelected;
    _leadingAnchorSelected = next;
    if (next) {
      _verticalVowelAnchorSelected = false;
      _horizontalVowelAnchorSelected = false;
    }
    notifyListeners();
  }

  void toggleVerticalVowelAnchor() {
    _verticalVowelAnchorSelected = !_verticalVowelAnchorSelected;
    _leadingAnchorSelected = false;
    notifyListeners();
  }

  void toggleHorizontalVowelAnchor() {
    _horizontalVowelAnchorSelected = !_horizontalVowelAnchorSelected;
    _leadingAnchorSelected = false;
    notifyListeners();
  }

  void setWpm(int wpm) {
    if (audioSelection.selectedWpm == wpm) {
      return;
    }
    audioSelection.selectedWpm = wpm;
    _settingsStore.saveWpm(wpm);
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
    if (_pronunciationHintController.accent == value) {
      return;
    }
    _settingsStore.saveAccent(value.key);
    _pronunciationHintController.setAccent(value);
    notifyListeners();
  }

  void setControlScope(ControlScope scope) {
    if (_controlScope == scope) {
      return;
    }
    _controlScope = scope;
    _settingsStore.saveControlScope(scope.name);
    _stageNav.resetForControlScopeChange();
    notifyListeners();
  }

  void applySettings({
    required int wpm,
    required Accent accent,
    ControlScope? controlScope,
  }) {
    if (audioSelection.selectedWpm != wpm) {
      audioSelection.selectedWpm = wpm;
    }
    _pronunciationHintController.setAccent(accent);
    if (controlScope != null) {
      _controlScope = controlScope;
      _stageNav.resetForControlScopeChange();
    }
    notifyListeners();
  }

  void onNextConsonant() {
    final bool preservePlayState =
        _controlScope == ControlScope.consonant && playHasBeenClicked;
    if (preservePlayState) {
      _suppressConsonantReset = true;
    }
    uiService.onNextConsonant();
    _suppressConsonantReset = false;
  }

  void onPreviousConsonant() {
    final bool preservePlayState =
        _controlScope == ControlScope.consonant && playHasBeenClicked;
    if (preservePlayState) {
      _suppressConsonantReset = true;
    }
    uiService.onPreviousConsonant();
    _suppressConsonantReset = false;
  }

  void onPreviousStage() {
    if (_stageController.previous()) {
      _resetStageState();
    }
  }

  void onNextStage() {
    if (_stageController.next()) {
      _resetStageState();
    }
  }

  void onNextVerticalVowel() {
    _stageNav.onNextVerticalVowel(uiService);
    notifyListeners();
  }

  void onPreviousVerticalVowel() {
    _stageNav.onPreviousVerticalVowel(uiService);
  }

  void onNextHorizontalVowel() {
    _stageNav.onNextHorizontalVowel(uiService);
    notifyListeners();
  }

  void onPreviousHorizontalVowel() {
    _stageNav.onPreviousHorizontalVowel(uiService);
  }

  void onPlayTapped() {
    if (!playEnabled) {
      return;
    }
    uiService.onPlayTapped(
      leadingActive: _leadingActive,
      verticalVowelActive: _stageNav.verticalVowelActive,
      horizontalVowelActive: _stageNav.horizontalVowelActive,
    );
    _stageNav.onPlayTapped(consonantController.currentConsonant);
    notifyListeners();
  }

  void _onControllerChanged() {
    if (!_suppressConsonantReset) {
      _stageNav.handleConsonantChanged(consonantController.currentConsonant);
    }
    _stageNav.autoActivateVowels(
      verticalController: verticalVowelController,
      horizontalController: horizontalVowelController,
    );
    _updateHangulGlyph();
    _pronunciationHintController.updateContext(
      leadingActive: _leadingActive,
      vowelActive:
          _stageNav.verticalVowelActive || _stageNav.horizontalVowelActive,
      horizontalVowelActive: _stageNav.horizontalVowelActive,
      consonant: consonantController.currentConsonant,
      verticalVowel: verticalVowelController.currentVowel,
      horizontalVowel: horizontalVowelController.currentVowel,
    );
    notifyListeners();
  }

  void _updateHangulGlyph() {
    if (_catalog == null) {
      _loadCatalog();
      return;
    }
    final bool vowelActive =
        _stageNav.verticalVowelActive || _stageNav.horizontalVowelActive;
    final PlayMode mode = resolvePlayMode(
      leadingActive: _leadingActive,
      vowelActive: vowelActive,
    );
    if (mode == PlayMode.syllable) {
      final String vowel = _stageNav.horizontalVowelActive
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
      _hangulGlyph = _stageNav.horizontalVowelActive
          ? horizontalVowelController.currentVowel
          : verticalVowelController.currentVowel;
      return;
    }
    _hangulGlyph = '';
  }

  void _onPronunciationHintChanged() {
    notifyListeners();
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

  void _onStageChanged() {
    _resetStageState();
    notifyListeners();
  }

  void _resetStageState() {
    _stageNav.resetForStageChange();
    _reloadStageVowels();
  }

  void _reloadStageVowels() {
    final List<int> stages = _stageController.teachingStages;
    verticalVowelController.loadForStages(stages);
    horizontalVowelController.loadForStages(stages);
  }

  void onNextStage1() {
    _stageNav.onNextStage1(uiService);
    if (_stageNav.playHasBeenClicked) {
      uiService.onPlayTapped(
        leadingActive: _leadingActive,
        verticalVowelActive: _stageNav.verticalVowelActive,
        horizontalVowelActive: _stageNav.horizontalVowelActive,
      );
    }
    notifyListeners();
  }

  void onPreviousStage1() {
    _stageNav.onPreviousStage1(uiService);
    if (_stageNav.playHasBeenClicked) {
      uiService.onPlayTapped(
        leadingActive: _leadingActive,
        verticalVowelActive: _stageNav.verticalVowelActive,
        horizontalVowelActive: _stageNav.horizontalVowelActive,
      );
    }
    notifyListeners();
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
    _pronunciationHintController.removeListener(_onPronunciationHintChanged);
    _stageController.removeListener(_onStageChanged);
    verticalVowelController.removeListener(_onControllerChanged);
    consonantController.removeListener(_onControllerChanged);
    horizontalVowelController.removeListener(_onControllerChanged);
    super.dispose();
  }
}
