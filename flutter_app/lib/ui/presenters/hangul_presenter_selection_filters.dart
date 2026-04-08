part of 'hangul_presenter.dart';

bool _shouldFilterToAllowedSyllables(HangulPresenter presenter) {
  return presenter.leadingActive &&
      (presenter.verticalVowelActive || presenter.horizontalVowelActive) &&
      presenter._glyphService.isCatalogReady;
}

String _selectedVowel(HangulPresenter presenter) {
  return presenter.horizontalVowelActive
      ? presenter.horizontalVowelGlyph
      : presenter.verticalVowelGlyph;
}

bool _currentSelectionIsAllowed(HangulPresenter presenter) {
  if (!_shouldFilterToAllowedSyllables(presenter)) {
    return true;
  }
  return presenter._glyphService.hasAllowedCombination(
    consonant: presenter.consonantGlyph,
    vowel: _selectedVowel(presenter),
    finalConsonant: presenter.terminatingActive &&
            presenter.terminatingConsonantGlyph.isNotEmpty
        ? presenter.terminatingConsonantGlyph
        : null,
    strictFinalRequired:
        presenter.isBatchimStage && presenter.terminatingActive,
  );
}

void _skipUnavailableConsonantSelections(
  HangulPresenter presenter, {
  required bool forward,
}) {
  if (!_shouldFilterToAllowedSyllables(presenter)) {
    return;
  }
  final int attempts = presenter.consonantController.consonants.length;
  if (attempts <= 0) {
    return;
  }
  for (var i = 0; i < attempts; i++) {
    if (_currentSelectionIsAllowed(presenter)) {
      return;
    }
    if (forward) {
      presenter.uiService.onNextConsonant();
    } else {
      presenter.uiService.onPreviousConsonant();
    }
  }
}

void _stepSelectedVowel(
  HangulPresenter presenter, {
  required bool forward,
}) {
  if (presenter.horizontalVowelActive) {
    if (forward) {
      presenter._stageFlow.onNextHorizontalVowel();
    } else {
      presenter._stageFlow.onPreviousHorizontalVowel();
    }
    return;
  }
  if (forward) {
    presenter._stageFlow.onNextVerticalVowel();
  } else {
    presenter._stageFlow.onPreviousVerticalVowel();
  }
}

void _skipUnavailableVowelSelections(
  HangulPresenter presenter, {
  required bool forward,
}) {
  if (!_shouldFilterToAllowedSyllables(presenter)) {
    return;
  }
  final int attempts = presenter.verticalVowelController.vowels.length +
      presenter.horizontalVowelController.vowels.length;
  if (attempts <= 0) {
    return;
  }
  for (var i = 0; i < attempts; i++) {
    if (_currentSelectionIsAllowed(presenter)) {
      return;
    }
    _stepSelectedVowel(
      presenter,
      forward: forward,
    );
  }
}

void _skipUnavailableFinalSelections(
  HangulPresenter presenter, {
  required bool forward,
}) {
  if (!presenter.terminatingActive ||
      !_shouldFilterToAllowedSyllables(presenter)) {
    return;
  }
  final int attempts =
      presenter._finalConsonantController.finalConsonants.length;
  if (attempts <= 0) {
    return;
  }
  for (var i = 0; i < attempts; i++) {
    if (_currentSelectionIsAllowed(presenter)) {
      return;
    }
    if (forward) {
      presenter._finalConsonantController.next();
    } else {
      presenter._finalConsonantController.previous();
    }
  }
}
