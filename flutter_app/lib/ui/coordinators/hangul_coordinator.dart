import '../controllers/anchor_toggle_controller.dart';
import '../controllers/consonant_controller.dart';
import '../controllers/control_scope_controller.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/play_controller.dart';
import '../controllers/play_flow_controller.dart';
import '../controllers/pronunciation_hint_controller.dart';
import '../controllers/stage_flow_controller.dart';
import '../controllers/vertical_vowel_controller.dart';
import '../controllers/panel_activation_controller.dart';
import 'hangul_state_coordinator.dart';

class HangulCoordinator {
  const HangulCoordinator.startup({
    required VerticalVowelController verticalVowelController,
    required ConsonantController consonantController,
    required PlayController playController,
  })  : _verticalVowelController = verticalVowelController,
        _consonantController = consonantController,
        _playController = playController,
        _horizontalVowelController = null,
        _anchorToggleController = null,
        _controlScopeController = null,
        _stageFlowController = null,
        _pronunciationHintController = null,
        _stateCoordinator = null,
        _playFlowController = null,
        _panelActivationController = null,
        _onAnyChange = null;

  const HangulCoordinator.presenter({
    required ConsonantController consonantController,
    required VerticalVowelController verticalVowelController,
    required HorizontalVowelController horizontalVowelController,
    required AnchorToggleController anchorToggleController,
    required ControlScopeController controlScopeController,
    required StageFlowController stageFlowController,
    required PronunciationHintController pronunciationHintController,
    required HangulStateCoordinator stateCoordinator,
    required PlayFlowController playFlowController,
    required PanelActivationController panelActivationController,
    required void Function() onAnyChange,
  })  : _consonantController = consonantController,
        _verticalVowelController = verticalVowelController,
        _horizontalVowelController = horizontalVowelController,
        _anchorToggleController = anchorToggleController,
        _controlScopeController = controlScopeController,
        _stageFlowController = stageFlowController,
        _pronunciationHintController = pronunciationHintController,
        _stateCoordinator = stateCoordinator,
        _playFlowController = playFlowController,
        _panelActivationController = panelActivationController,
        _onAnyChange = onAnyChange,
        _playController = null;

  final VerticalVowelController _verticalVowelController;
  final ConsonantController _consonantController;
  final PlayController? _playController;
  final HorizontalVowelController? _horizontalVowelController;
  final AnchorToggleController? _anchorToggleController;
  final ControlScopeController? _controlScopeController;
  final StageFlowController? _stageFlowController;
  final PronunciationHintController? _pronunciationHintController;
  final HangulStateCoordinator? _stateCoordinator;
  final PlayFlowController? _playFlowController;
  final PanelActivationController? _panelActivationController;
  final void Function()? _onAnyChange;

  void start() {
    _verticalVowelController.load();
    _consonantController.load();
    _playController?.preload();
  }

  void bind() {
    if (_onAnyChange == null) {
      return;
    }
    _pronunciationHintController?.addListener(_onAnyChange!);
    _anchorToggleController?.addListener(_onAnchorTogglesChanged);
    _controlScopeController?.addListener(_onAnyChange!);
    _stageFlowController?.addListener(_onAnyChange!);
    _panelActivationController?.addListener(_onPanelActivationChanged);
    _consonantController.addListener(_onInputsChanged);
    _verticalVowelController.addListener(_onInputsChanged);
    _horizontalVowelController?.addListener(_onInputsChanged);
  }

  void unbind() {
    if (_onAnyChange == null) {
      return;
    }
    _pronunciationHintController?.removeListener(_onAnyChange!);
    _anchorToggleController?.removeListener(_onAnchorTogglesChanged);
    _controlScopeController?.removeListener(_onAnyChange!);
    _stageFlowController?.removeListener(_onAnyChange!);
    _panelActivationController?.removeListener(_onPanelActivationChanged);
    _consonantController.removeListener(_onInputsChanged);
    _verticalVowelController.removeListener(_onInputsChanged);
    _horizontalVowelController?.removeListener(_onInputsChanged);
  }

  void onInputsChanged({bool? leadingActive}) {
    if (_playFlowController?.suppressConsonantReset ?? false) {
      return;
    }
    _stateCoordinator?.onInputsChanged(
      leadingActive:
          leadingActive ?? _panelActivationController?.leadingActive ?? true,
    );
    _onAnyChange?.call();
  }

  void onInputsChangedPreservingPlayState({bool? leadingActive}) {
    _stateCoordinator?.onInputsChanged(
      leadingActive:
          leadingActive ?? _panelActivationController?.leadingActive ?? true,
      preservePlayState: true,
    );
    _onAnyChange?.call();
  }

  void _onInputsChanged() {
    onInputsChanged();
  }

  void _onPanelActivationChanged() {
    onInputsChanged();
  }

  void _onAnchorTogglesChanged() {
    if (_anchorToggleController != null &&
        (_anchorToggleController!.verticalVowelSelected ||
            _anchorToggleController!.horizontalVowelSelected ||
            _anchorToggleController!.terminatingSelected)) {
      _stageFlowController?.resetPlayState();
    }
    _onAnyChange?.call();
  }
}
