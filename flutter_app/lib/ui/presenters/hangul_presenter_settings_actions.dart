part of 'hangul_presenter.dart';

void _setWpm(HangulPresenter presenter, int wpm) {
  presenter._settingsController.setWpm(wpm);
  presenter.notifyListeners();
}

void _setAccent(HangulPresenter presenter, Accent value) {
  presenter._settingsController.setAccent(value);
  presenter.notifyListeners();
}

void _setControlScope(HangulPresenter presenter, ControlScope scope) {
  presenter._controlScopeController.setScopeFromDropdown(scope);
  presenter.notifyListeners();
}

void _applySettings(
  HangulPresenter presenter, {
  required int wpm,
  required Accent accent,
  ControlScope? controlScope,
  bool? leadingAnchorSelected,
  bool? verticalVowelAnchorSelected,
  bool? horizontalVowelAnchorSelected,
}) {
  presenter._settingsController.applySettings(wpm: wpm, accent: accent);
  if (leadingAnchorSelected != null &&
      verticalVowelAnchorSelected != null &&
      horizontalVowelAnchorSelected != null) {
    presenter._anchorToggleController.applySelections(
      leadingSelected: leadingAnchorSelected,
      verticalVowelSelected: verticalVowelAnchorSelected,
      horizontalVowelSelected: horizontalVowelAnchorSelected,
    );
    presenter._controlScopeController.syncFromAnchors(
      save: true,
      resetStageNav: true,
    );
  } else if (controlScope != null) {
    presenter._controlScopeController.setScopeFromSettings(controlScope);
  }
  presenter.notifyListeners();
}
