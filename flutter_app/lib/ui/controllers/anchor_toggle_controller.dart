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
  bool get terminatingSelected => _state.terminatingSelected;

  void toggleLeading() {
    _state.toggleLeading();
  }

  void toggleVerticalVowel() {
    _state.toggleVerticalVowel();
  }

  void toggleHorizontalVowel() {
    _state.toggleHorizontalVowel();
  }

  void toggleTerminating() {
    _state.toggleTerminating();
  }

  void applySelections({
    required bool leadingSelected,
    required bool verticalVowelSelected,
    required bool horizontalVowelSelected,
    required bool terminatingSelected,
  }) {
    _state.setSelections(
      leadingSelected: leadingSelected,
      verticalVowelSelected: verticalVowelSelected,
      horizontalVowelSelected: horizontalVowelSelected,
      terminatingSelected: terminatingSelected,
    );
  }

  void setScope(ControlScope scope) {
    if (scope == ControlScope.consonant) {
      _state.setSelections(
        leadingSelected: true,
        verticalVowelSelected: false,
        horizontalVowelSelected: false,
        terminatingSelected: false,
      );
      return;
    }
    _state.setSelections(
      leadingSelected: false,
      verticalVowelSelected: _state.verticalVowelSelected,
      horizontalVowelSelected: _state.horizontalVowelSelected,
      terminatingSelected: false,
    );
  }

  void clearTerminating() {
    if (!_state.terminatingSelected) {
      return;
    }
    _state.setSelections(
      leadingSelected: _state.leadingSelected,
      verticalVowelSelected: _state.verticalVowelSelected,
      horizontalVowelSelected: _state.horizontalVowelSelected,
      terminatingSelected: false,
    );
  }

  ControlScope? get impliedScope {
    if (_state.leadingSelected || _state.terminatingSelected) {
      return ControlScope.consonant;
    }
    if (_state.verticalVowelSelected || _state.horizontalVowelSelected) {
      return ControlScope.vowel;
    }
    return null;
  }

  void _onStateChanged() {
    _settingsStore.saveLeadingAnchorSelected(_state.leadingSelected);
    _settingsStore
        .saveVerticalVowelAnchorSelected(_state.verticalVowelSelected);
    _settingsStore.saveHorizontalVowelAnchorSelected(
      _state.horizontalVowelSelected,
    );
    _settingsStore.saveTerminatingAnchorSelected(_state.terminatingSelected);
    notifyListeners();
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    super.dispose();
  }
}
