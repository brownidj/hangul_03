import 'package:flutter/foundation.dart';

import '../../domain/audio_selection.dart';
import '../../domain/accent.dart';
import '../../domain/hangul_errors.dart';
import '../../infra/consonant_yaml_loader.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/settings_store.dart';
import '../../infra/vowel_yaml_loader.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/consonant_controller.dart';
import '../controllers/pronunciation_hint_controller.dart';
import '../controllers/anchor_toggle_controller.dart';
import '../controllers/control_scope_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/stage_flow_controller.dart';
import '../controllers/vertical_vowel_controller.dart';
import '../controllers/play_flow_controller.dart';
import '../controllers/panel_activation_controller.dart';
import '../coordinators/hangul_coordinator.dart';
import '../coordinators/hangul_state_coordinator.dart';
import '../services/hangul_glyph_service.dart';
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
    _glyphService = HangulGlyphService(loader: _syllableLoader);
    _settingsStore = settingsStore;
    _anchorToggleController = AnchorToggleController(
      settingsStore: _settingsStore,
    );
    _stageFlow = StageFlowController(
      verticalController: verticalVowelController,
      horizontalController: horizontalVowelController,
      uiService: uiService,
    );
    _controlScopeController = ControlScopeController(
      settingsStore: _settingsStore,
      anchorToggleController: _anchorToggleController,
      onScopeReset: _stageFlow.resetForControlScopeChange,
    );
    _pronunciationHintController = PronunciationHintController(
      consonantLoader: consonantLoader,
      vowelLoader: vowelLoader,
      syllableLoader: syllableLoader,
    );
    _settingsController = SettingsController(
      settingsStore: _settingsStore,
      audioSelection: audioSelection,
      pronunciationHintController: _pronunciationHintController,
    );
    _stateCoordinator = HangulStateCoordinator(
      stageFlow: _stageFlow,
      consonantController: consonantController,
      verticalVowelController: verticalVowelController,
      horizontalVowelController: horizontalVowelController,
      pronunciationHintController: _pronunciationHintController,
      glyphService: _glyphService,
      onGlyphUpdated: (glyph) => _hangulGlyph = glyph,
      onStateUpdated: notifyListeners,
    );
    _playFlow = PlayFlowController(
      stageFlow: _stageFlow,
      uiService: uiService,
    );
    _panelActivationController = PanelActivationController();
    _coordinator = HangulCoordinator.presenter(
      consonantController: consonantController,
      verticalVowelController: verticalVowelController,
      horizontalVowelController: horizontalVowelController,
      anchorToggleController: _anchorToggleController,
      controlScopeController: _controlScopeController,
      stageFlowController: _stageFlow,
      pronunciationHintController: _pronunciationHintController,
      stateCoordinator: _stateCoordinator,
      playFlowController: _playFlow,
      panelActivationController: _panelActivationController,
      onAnyChange: notifyListeners,
    );
    _coordinator.bind();
  }

  final VerticalVowelController verticalVowelController;
  final ConsonantController consonantController;
  final HorizontalVowelController horizontalVowelController;
  final HangulUIService uiService;
  final AudioSelection audioSelection;
  late final SyllableYamlLoader _syllableLoader;
  late final HangulGlyphService _glyphService;
  late final SettingsStore _settingsStore;
  late final AnchorToggleController _anchorToggleController;
  late final ControlScopeController _controlScopeController;
  late final PronunciationHintController _pronunciationHintController;
  late final SettingsController _settingsController;
  late final HangulStateCoordinator _stateCoordinator;
  late final PlayFlowController _playFlow;
  late final HangulCoordinator _coordinator;
  late final PanelActivationController _panelActivationController;
  late final StageFlowController _stageFlow;
  String _hangulGlyph = '';

  bool get leadingActive => _panelActivationController.leadingActive;
  bool get verticalVowelActive => _stageFlow.verticalVowelActive;
  bool get horizontalVowelActive => _stageFlow.horizontalVowelActive;
  bool get terminatingActive => _panelActivationController.terminatingActive;
  bool get leadingAnchorSelected => _anchorToggleController.leadingSelected;
  bool get verticalVowelAnchorSelected =>
      _anchorToggleController.verticalVowelSelected;
  bool get horizontalVowelAnchorSelected =>
      _anchorToggleController.horizontalVowelSelected;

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
  String get syllableHintText =>
      _pronunciationHintController.syllableHintText;
  String get vowelHintText => _pronunciationHintController.vowelHintText;
  Accent get accent => _pronunciationHintController.accent;
  ControlScope get controlScope => _controlScopeController.scope;
  bool get stage1NavEnabled => _stageFlow.stage1NavEnabled;
  bool get playHasBeenClicked => _stageFlow.playHasBeenClicked;
  int get wpm => audioSelection.selectedWpm;
  String get stageName => _stageFlow.stageName;
  bool get stagePreviousEnabled => _stageFlow.stagePreviousEnabled;
  bool get stageNextEnabled => _stageFlow.stageNextEnabled;

  bool get playEnabled =>
      leadingActive ||
      _stageFlow.verticalVowelActive ||
      _stageFlow.horizontalVowelActive;

  void setLeadingActive(bool value) {
    _panelActivationController.setLeadingActive(value);
  }

  void setVerticalVowelActive(bool value) {
    _stageFlow.setVerticalVowelActive(value);
  }

  void setHorizontalVowelActive(bool value) {
    _stageFlow.setHorizontalVowelActive(value);
  }

  void toggleLeadingAnchor() {
    _anchorToggleController.toggleLeading();
  }

  void toggleVerticalVowelAnchor() {
    _anchorToggleController.toggleVerticalVowel();
  }

  void toggleHorizontalVowelAnchor() {
    _anchorToggleController.toggleHorizontalVowel();
  }

  void setWpm(int wpm) {
    _settingsController.setWpm(wpm);
    notifyListeners();
  }

  void setTerminatingActive(bool value) {
    _panelActivationController.setTerminatingActive(value);
  }

  void setAccent(Accent value) {
    _settingsController.setAccent(value);
    notifyListeners();
  }

  void setControlScope(ControlScope scope) {
    _controlScopeController.setScopeFromDropdown(scope);
    notifyListeners();
  }

  void applySettings({
    required int wpm,
    required Accent accent,
    ControlScope? controlScope,
    bool? leadingAnchorSelected,
    bool? verticalVowelAnchorSelected,
    bool? horizontalVowelAnchorSelected,
  }) {
    _settingsController.applySettings(wpm: wpm, accent: accent);
    if (leadingAnchorSelected != null &&
        verticalVowelAnchorSelected != null &&
        horizontalVowelAnchorSelected != null) {
      _anchorToggleController.applySelections(
        leadingSelected: leadingAnchorSelected,
        verticalVowelSelected: verticalVowelAnchorSelected,
        horizontalVowelSelected: horizontalVowelAnchorSelected,
      );
      _controlScopeController.syncFromAnchors(
        save: true,
        resetStageNav: true,
      );
    } else if (controlScope != null) {
      _controlScopeController.setScopeFromSettings(controlScope);
    }
    notifyListeners();
  }

  void onNextConsonant() {
    _playFlow.withConsonantChangeSuppressed(
      controlScope,
      playHasBeenClicked,
      uiService.onNextConsonant,
      forceReset: leadingAnchorSelected,
      preserveWhenAnchored:
          verticalVowelAnchorSelected || horizontalVowelAnchorSelected,
    );
  }

  void onPreviousConsonant() {
    _playFlow.withConsonantChangeSuppressed(
      controlScope,
      playHasBeenClicked,
      uiService.onPreviousConsonant,
      forceReset: leadingAnchorSelected,
      preserveWhenAnchored:
          verticalVowelAnchorSelected || horizontalVowelAnchorSelected,
    );
  }

  void onPreviousStage() {
    _stageFlow.onPreviousStage();
    notifyListeners();
  }

  void onNextStage() {
    _stageFlow.onNextStage();
    notifyListeners();
  }

  void onNextVerticalVowel() {
    _stageFlow.onNextVerticalVowel();
    if (verticalVowelAnchorSelected || horizontalVowelAnchorSelected) {
      _stageFlow.resetPlayState();
    }
    notifyListeners();
  }

  void onPreviousVerticalVowel() {
    _stageFlow.onPreviousVerticalVowel();
    if (verticalVowelAnchorSelected || horizontalVowelAnchorSelected) {
      _stageFlow.resetPlayState();
    }
  }

  void onNextHorizontalVowel() {
    _stageFlow.onNextHorizontalVowel();
    if (verticalVowelAnchorSelected || horizontalVowelAnchorSelected) {
      _stageFlow.resetPlayState();
    }
    notifyListeners();
  }

  void onPreviousHorizontalVowel() {
    _stageFlow.onPreviousHorizontalVowel();
    if (verticalVowelAnchorSelected || horizontalVowelAnchorSelected) {
      _stageFlow.resetPlayState();
    }
  }

  void onPlayTapped() {
    if (!playEnabled) {
      return;
    }
    _playFlow.onPlayTapped(leadingActive: leadingActive);
    _stageFlow.onPlayTapped(consonantController.currentConsonant);
    notifyListeners();
  }

  void onNextStage1() {
    _stageFlow.onNextStage1(leadingActive: leadingActive);
    notifyListeners();
  }

  void onPreviousStage1() {
    _stageFlow.onPreviousStage1(leadingActive: leadingActive);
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
    _coordinator.unbind();
    _anchorToggleController.dispose();
    _controlScopeController.dispose();
    _stageFlow.dispose();
    super.dispose();
  }
}
