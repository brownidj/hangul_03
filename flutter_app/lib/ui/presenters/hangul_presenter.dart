import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/audio_selection.dart';
import '../../domain/accent.dart';
import '../../domain/hangul_errors.dart';
import '../../infra/consonant_yaml_loader.dart';
import '../../infra/final_yaml_loader.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/settings_store.dart';
import '../../infra/vowel_yaml_loader.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/consonant_controller.dart';
import '../controllers/final_consonant_controller.dart';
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

part 'hangul_presenter_settings_actions.dart';
part 'hangul_presenter_interaction_actions.dart';
part 'hangul_presenter_selection_filters.dart';
part 'hangul_presenter_batchim_data.dart';
part 'hangul_presenter_public_api.dart';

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
    FinalConsonantController? finalConsonantController,
  }) {
    _syllableLoader = syllableLoader;
    _glyphService = HangulGlyphService(loader: _syllableLoader);
    _settingsStore = settingsStore;
    _anchorToggleController = AnchorToggleController(
      settingsStore: _settingsStore,
    );
    _finalConsonantController = finalConsonantController ??
        FinalConsonantController(loader: const FinalYamlLoader());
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
      isTerminatingActive: () => _panelActivationController.terminatingActive,
      selectedFinalConsonant: () =>
          _finalConsonantController.currentFinalConsonant,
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
    _finalConsonantController.addListener(_onFinalConsonantChanged);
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
  late final FinalConsonantController _finalConsonantController;
  String _hangulGlyph = '';
  BatchimActivityMode _batchimActivityMode = BatchimActivityMode.exerciseA;
  int _exerciseAIndex = 0;
  int _exerciseBIndex = 0;
  int _exerciseCIndex = 0;
  String _exerciseFeedback = '';
  bool? _exerciseCorrect;

  String? _mapError(HangulError? error) {
    return switch (error?.code) {
      null => null,
      HangulErrorCode.assetMissing => 'Missing audio or data asset.',
      HangulErrorCode.invalidFormat => 'Invalid data format.',
      HangulErrorCode.emptyDataset => 'No data available.',
      HangulErrorCode.unknown => 'Unexpected error.',
    };
  }

  @override
  void dispose() {
    _coordinator.unbind();
    _finalConsonantController.removeListener(_onFinalConsonantChanged);
    _finalConsonantController.dispose();
    _anchorToggleController.dispose();
    _controlScopeController.dispose();
    _stageFlow.dispose();
    super.dispose();
  }

  void _onFinalConsonantChanged() {
    _coordinator.onInputsChanged(leadingActive: leadingActive);
  }

  void _resetBatchimActivityMode() {
    _batchimActivityMode = isBatchimStage
        ? BatchimActivityMode.exerciseA
        : BatchimActivityMode.learn;
    _exerciseAIndex = 0;
    _exerciseBIndex = 0;
    _exerciseCIndex = 0;
    _exerciseFeedback = '';
    _exerciseCorrect = null;
  }

  void enforceAnchorPolicyForStage() {
    if (isBatchimBasicsStage1) {
      _anchorToggleController.applySelections(
        leadingSelected: false,
        verticalVowelSelected: false,
        horizontalVowelSelected: false,
        terminatingSelected: true,
      );
      return;
    }
    if (isBatchimBasicsStage2) {
      _anchorToggleController.applySelections(
        leadingSelected: true,
        verticalVowelSelected: false,
        horizontalVowelSelected: false,
        terminatingSelected: true,
      );
      return;
    }
    if (!isBatchimStage) {
      _anchorToggleController.clearTerminating();
      if (!leadingAnchorSelected &&
          !verticalVowelAnchorSelected &&
          !horizontalVowelAnchorSelected) {
        _anchorToggleController.applySelections(
          leadingSelected: true,
          verticalVowelSelected: false,
          horizontalVowelSelected: false,
          terminatingSelected: false,
        );
      }
    }
  }
}
