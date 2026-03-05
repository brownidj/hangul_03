import 'package:flutter/foundation.dart';

import '../../infra/settings_store.dart';
import '../control_scope.dart';
import 'anchor_toggle_controller.dart';

class ControlScopeController extends ChangeNotifier {
  ControlScopeController({
    required SettingsStore settingsStore,
    required AnchorToggleController anchorToggleController,
    required VoidCallback onScopeReset,
  })  : _settingsStore = settingsStore,
        _anchorToggleController = anchorToggleController,
        _onScopeReset = onScopeReset {
    _anchorToggleController.addListener(_onAnchorsChanged);
  }

  final SettingsStore _settingsStore;
  final AnchorToggleController _anchorToggleController;
  final VoidCallback _onScopeReset;
  ControlScope _scope = ControlScope.vowel;

  ControlScope get scope => _scope;

  void setScopeFromDropdown(ControlScope scope) {
    _setScope(scope, save: true, resetStageNav: true);
    _anchorToggleController.setScope(scope);
  }

  void setScopeFromSettings(ControlScope scope) {
    _setScope(scope, save: true, resetStageNav: true);
    _anchorToggleController.setScope(scope);
  }

  void syncFromAnchors({bool save = true, bool resetStageNav = true}) {
    final ControlScope? impliedScope = _anchorToggleController.impliedScope;
    if (impliedScope == null) {
      return;
    }
    _setScope(impliedScope, save: save, resetStageNav: resetStageNav);
  }

  void _setScope(
    ControlScope scope, {
    required bool save,
    required bool resetStageNav,
  }) {
    if (_scope == scope) {
      return;
    }
    _scope = scope;
    if (save) {
      _settingsStore.saveControlScope(scope.name);
    }
    if (resetStageNav) {
      _onScopeReset();
    }
    notifyListeners();
  }

  void _onAnchorsChanged() {
    syncFromAnchors(save: true, resetStageNav: true);
  }

  @override
  void dispose() {
    _anchorToggleController.removeListener(_onAnchorsChanged);
    super.dispose();
  }
}
