import 'package:flutter/foundation.dart';

import '../../infra/settings_store.dart';
import '../control_scope.dart';
import 'anchor_toggle_state.dart';

class AnchorToggleController extends ChangeNotifier {
  AnchorToggleController({
    required SettingsStore settingsStore,
  }) : _settingsStore = settingsStore {
    _state.addListener(_onStateChanged);
  }

  final SettingsStore _settingsStore;
  final AnchorToggleState _state = AnchorToggleState();

  bool get leadingSelected => _state.leadingSelected;
  bool get verticalVowelSelected => _state.verticalVowelSelected;
  bool get horizontalVowelSelected => _state.horizontalVowelSelected;

  void toggleLeading() {
    _state.toggleLeading();
  }

  void toggleVerticalVowel() {
    _state.toggleVerticalVowel();
  }

  void toggleHorizontalVowel() {
    _state.toggleHorizontalVowel();
  }

  void applySelections({
    required bool leadingSelected,
    required bool verticalVowelSelected,
    required bool horizontalVowelSelected,
  }) {
    _state.setSelections(
      leadingSelected: leadingSelected,
      verticalVowelSelected: verticalVowelSelected,
      horizontalVowelSelected: horizontalVowelSelected,
    );
  }

  void setScope(ControlScope scope) {
    if (scope == ControlScope.consonant) {
      _state.setSelections(
        leadingSelected: true,
        verticalVowelSelected: false,
        horizontalVowelSelected: false,
      );
      return;
    }
    _state.setSelections(
      leadingSelected: false,
      verticalVowelSelected: _state.verticalVowelSelected,
      horizontalVowelSelected: _state.horizontalVowelSelected,
    );
  }

  ControlScope? get impliedScope {
    if (_state.leadingSelected) {
      return ControlScope.consonant;
    }
    if (_state.verticalVowelSelected || _state.horizontalVowelSelected) {
      return ControlScope.vowel;
    }
    return null;
  }

  void _onStateChanged() {
    _settingsStore.saveLeadingAnchorSelected(_state.leadingSelected);
    _settingsStore.saveVerticalVowelAnchorSelected(_state.verticalVowelSelected);
    _settingsStore.saveHorizontalVowelAnchorSelected(
      _state.horizontalVowelSelected,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    super.dispose();
  }
}
