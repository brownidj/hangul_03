part of 'hangul_presenter.dart';

void _onNextConsonant(HangulPresenter presenter) {
  presenter._playFlow.withConsonantChangeSuppressed(
    presenter.controlScope,
    presenter.playHasBeenClicked,
    presenter.uiService.onNextConsonant,
    forceReset: presenter.leadingAnchorSelected,
    preserveWhenAnchored: presenter.verticalVowelAnchorSelected ||
        presenter.horizontalVowelAnchorSelected,
  );
}

void _onPreviousConsonant(HangulPresenter presenter) {
  presenter._playFlow.withConsonantChangeSuppressed(
    presenter.controlScope,
    presenter.playHasBeenClicked,
    presenter.uiService.onPreviousConsonant,
    forceReset: presenter.leadingAnchorSelected,
    preserveWhenAnchored: presenter.verticalVowelAnchorSelected ||
        presenter.horizontalVowelAnchorSelected,
  );
}

void _onPreviousStage(HangulPresenter presenter) {
  final bool changed = presenter._stageFlow.onPreviousStage();
  if (changed) {
    unawaited(
      presenter.consonantController.loadForTeachingStages(
        _consonantStagesForStageIndex(presenter.stageIndex),
      ),
    );
    unawaited(presenter._settingsStore.saveStageIndex(presenter.stageIndex));
  }
  presenter.notifyListeners();
}

void _onNextStage(HangulPresenter presenter) {
  final bool changed = presenter._stageFlow.onNextStage();
  if (changed) {
    unawaited(
      presenter.consonantController.loadForTeachingStages(
        _consonantStagesForStageIndex(presenter.stageIndex),
      ),
    );
    unawaited(presenter._settingsStore.saveStageIndex(presenter.stageIndex));
  }
  presenter.notifyListeners();
}

void _onNextVerticalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onNextVerticalVowel();
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
  presenter.notifyListeners();
}

void _onPreviousVerticalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onPreviousVerticalVowel();
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
}

void _onNextHorizontalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onNextHorizontalVowel();
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
  presenter.notifyListeners();
}

void _onPreviousHorizontalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onPreviousHorizontalVowel();
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
}

void _onPlayTapped(HangulPresenter presenter) {
  if (!presenter.playEnabled) {
    return;
  }
  presenter._playFlow.onPlayTapped(leadingActive: presenter.leadingActive);
  presenter._stageFlow
      .onPlayTapped(presenter.consonantController.currentConsonant);
  presenter.notifyListeners();
}

void _onNextStage1(HangulPresenter presenter) {
  presenter._stageFlow.onNextStage1(leadingActive: presenter.leadingActive);
  presenter.notifyListeners();
}

void _onPreviousStage1(HangulPresenter presenter) {
  presenter._stageFlow.onPreviousStage1(leadingActive: presenter.leadingActive);
  presenter.notifyListeners();
}

void _restoreStageIndex(HangulPresenter presenter, int stageIndex) {
  presenter._stageFlow.setStageIndex(stageIndex);
  unawaited(
    presenter.consonantController.loadForTeachingStages(
      _consonantStagesForStageIndex(presenter.stageIndex),
    ),
  );
}

List<String> _consonantStagesForStageIndex(int stageIndex) {
  if (stageIndex >= 3) {
    return const ['base', 'aspirated'];
  }
  return const ['base'];
}
