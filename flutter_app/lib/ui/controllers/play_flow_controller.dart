import 'package:flutter/foundation.dart';

import '../control_scope.dart';
import '../services/hangul_ui_service.dart';
import 'stage_flow_controller.dart';

class PlayFlowController extends ChangeNotifier {
  PlayFlowController({
    required StageFlowController stageFlow,
    required HangulUIService uiService,
  })  : _stageFlow = stageFlow,
        _uiService = uiService;

  final StageFlowController _stageFlow;
  final HangulUIService _uiService;
  bool _suppressConsonantReset = false;

  bool get suppressConsonantReset => _suppressConsonantReset;

  void withConsonantChangeSuppressed(
    ControlScope scope,
    bool playHasBeenClicked,
    VoidCallback action, {
    bool forceReset = false,
    bool preserveWhenAnchored = false,
    VoidCallback? onPreservedChangeApplied,
  }) {
    final bool preservePlayState = !forceReset &&
        playHasBeenClicked &&
        (scope == ControlScope.consonant || preserveWhenAnchored);
    if (preservePlayState) {
      _suppressConsonantReset = true;
    }
    action();
    _suppressConsonantReset = false;
    if (preservePlayState) {
      onPreservedChangeApplied?.call();
    }
  }

  void onPlayTapped({
    required bool leadingActive,
    String? syllableGlyph,
  }) {
    if (!leadingActive &&
        !_stageFlow.verticalVowelActive &&
        !_stageFlow.horizontalVowelActive) {
      return;
    }
    _uiService.onPlayTapped(
      leadingActive: leadingActive,
      verticalVowelActive: _stageFlow.verticalVowelActive,
      horizontalVowelActive: _stageFlow.horizontalVowelActive,
      syllableGlyph: syllableGlyph,
    );
  }
}
