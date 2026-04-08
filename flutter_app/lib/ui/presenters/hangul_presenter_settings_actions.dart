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

void _setIncludeSpecialSyllables(HangulPresenter presenter, bool include) {
  if (presenter._glyphService.includeSpecialSyllables == include) {
    return;
  }
  presenter._glyphService.setIncludeSpecialSyllables(include);
  unawaited(presenter._settingsStore.saveIncludeSpecialSyllables(include));
  presenter._coordinator
      .onInputsChanged(leadingActive: presenter.leadingActive);
  if (!presenter._glyphService.isCatalogReady) {
    unawaited(
      presenter._glyphService.ensureCatalogLoaded().then((_) {
        presenter._coordinator
            .onInputsChanged(leadingActive: presenter.leadingActive);
      }),
    );
  }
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
  bool? terminatingAnchorSelected,
  bool? includeSpecialSyllables,
}) {
  presenter._settingsController.applySettings(wpm: wpm, accent: accent);
  if (includeSpecialSyllables != null) {
    presenter._glyphService.setIncludeSpecialSyllables(includeSpecialSyllables);
  }
  if (leadingAnchorSelected != null &&
      verticalVowelAnchorSelected != null &&
      horizontalVowelAnchorSelected != null &&
      terminatingAnchorSelected != null) {
    presenter._anchorToggleController.applySelections(
      leadingSelected: leadingAnchorSelected,
      verticalVowelSelected: verticalVowelAnchorSelected,
      horizontalVowelSelected: horizontalVowelAnchorSelected,
      terminatingSelected: terminatingAnchorSelected,
    );
    presenter._controlScopeController.syncFromAnchors(
      save: true,
      resetStageNav: true,
    );
  } else if (controlScope != null) {
    presenter._controlScopeController.setScopeFromSettings(controlScope);
  }
  presenter._coordinator
      .onInputsChanged(leadingActive: presenter.leadingActive);
  if (!presenter._glyphService.isCatalogReady) {
    unawaited(
      presenter._glyphService.ensureCatalogLoaded().then((_) {
        presenter._coordinator
            .onInputsChanged(leadingActive: presenter.leadingActive);
      }),
    );
  }
  presenter.notifyListeners();
}
