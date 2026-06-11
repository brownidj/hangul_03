part of 'hangul_presenter.dart';

void _onNextConsonant(HangulPresenter presenter) {
  final bool vowelAnchored = presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected;
  presenter._playFlow.withConsonantChangeSuppressed(
    presenter.controlScope,
    presenter.playHasBeenClicked,
    () {
      presenter.uiService.onNextConsonant();
      _skipUnavailableConsonantSelections(
        presenter,
        forward: true,
      );
    },
    forceReset: presenter.leadingAnchorSelected,
    preserveWhenAnchored: vowelAnchored,
    onPreservedChangeApplied: () => _onAnchoredConsonantStepApplied(
      presenter,
      vowelAnchored: vowelAnchored,
    ),
  );
}

void _onPreviousConsonant(HangulPresenter presenter) {
  final bool vowelAnchored = presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected;
  presenter._playFlow.withConsonantChangeSuppressed(
    presenter.controlScope,
    presenter.playHasBeenClicked,
    () {
      presenter.uiService.onPreviousConsonant();
      _skipUnavailableConsonantSelections(
        presenter,
        forward: false,
      );
    },
    forceReset: presenter.leadingAnchorSelected,
    preserveWhenAnchored: vowelAnchored,
    onPreservedChangeApplied: () => _onAnchoredConsonantStepApplied(
      presenter,
      vowelAnchored: vowelAnchored,
    ),
  );
}

void _onAnchoredConsonantStepApplied(
  HangulPresenter presenter, {
  required bool vowelAnchored,
}) {
  presenter._coordinator.onInputsChangedPreservingPlayState(
    leadingActive: presenter.leadingActive,
  );
  if (!vowelAnchored || !presenter.playHasBeenClicked) {
    return;
  }
  presenter._playFlow.onPlayTapped(
    leadingActive: presenter.leadingActive,
    syllableGlyph: presenter.hangulGlyph,
  );
}

void _onPreviousStage(HangulPresenter presenter) {
  final bool changed = presenter._stageFlow.onPreviousStage();
  if (changed) {
    presenter._resetBatchimActivityMode();
    unawaited(
      presenter.consonantController.loadForTeachingStages(
        _consonantStagesForStageIndex(presenter.stageIndex),
      ),
    );
    unawaited(_syncFinalConsonantsForStage(presenter));
    unawaited(presenter._settingsStore.saveStageIndex(presenter.stageIndex));
  }
  presenter.notifyListeners();
}

void _onNextStage(HangulPresenter presenter) {
  final bool changed = presenter._stageFlow.onNextStage();
  if (changed) {
    presenter._resetBatchimActivityMode();
    unawaited(
      presenter.consonantController.loadForTeachingStages(
        _consonantStagesForStageIndex(presenter.stageIndex),
      ),
    );
    unawaited(_syncFinalConsonantsForStage(presenter));
    unawaited(presenter._settingsStore.saveStageIndex(presenter.stageIndex));
  }
  presenter.notifyListeners();
}

void _onSelectStage(HangulPresenter presenter, int stageIndex) {
  final bool changed = presenter._stageFlow.setStageIndex(stageIndex);
  if (changed) {
    presenter._resetBatchimActivityMode();
    unawaited(
      presenter.consonantController.loadForTeachingStages(
        _consonantStagesForStageIndex(presenter.stageIndex),
      ),
    );
    unawaited(_syncFinalConsonantsForStage(presenter));
    unawaited(presenter._settingsStore.saveStageIndex(presenter.stageIndex));
  }
  presenter.notifyListeners();
}

void _onNextVerticalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onNextVerticalVowel();
  _skipUnavailableVowelSelections(
    presenter,
    forward: true,
  );
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
  presenter.notifyListeners();
}

void _onPreviousVerticalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onPreviousVerticalVowel();
  _skipUnavailableVowelSelections(
    presenter,
    forward: false,
  );
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
}

void _onNextHorizontalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onNextHorizontalVowel();
  _skipUnavailableVowelSelections(
    presenter,
    forward: true,
  );
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
  presenter.notifyListeners();
}

void _onPreviousHorizontalVowel(HangulPresenter presenter) {
  presenter._stageFlow.onPreviousHorizontalVowel();
  _skipUnavailableVowelSelections(
    presenter,
    forward: false,
  );
  if (presenter.verticalVowelAnchorSelected ||
      presenter.horizontalVowelAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
}

void _onPlayTapped(HangulPresenter presenter) {
  if (!presenter.playEnabled) {
    return;
  }
  presenter._playFlow.onPlayTapped(
    leadingActive: presenter.leadingActive,
    syllableGlyph: presenter.hangulGlyph,
  );
  presenter._stageFlow
      .onPlayTapped(presenter.consonantController.currentConsonant);
  presenter.notifyListeners();
}

void _onNextStage1(HangulPresenter presenter) {
  presenter._stageFlow.onNextStage1();
  _skipUnavailableVowelSelections(
    presenter,
    forward: true,
  );
  if (presenter.playHasBeenClicked) {
    presenter._playFlow.onPlayTapped(
      leadingActive: presenter.leadingActive,
      syllableGlyph: presenter.hangulGlyph,
    );
  }
  presenter.notifyListeners();
}

void _onPreviousStage1(HangulPresenter presenter) {
  presenter._stageFlow.onPreviousStage1();
  _skipUnavailableVowelSelections(
    presenter,
    forward: false,
  );
  if (presenter.playHasBeenClicked) {
    presenter._playFlow.onPlayTapped(
      leadingActive: presenter.leadingActive,
      syllableGlyph: presenter.hangulGlyph,
    );
  }
  presenter.notifyListeners();
}

void _restoreStageIndex(HangulPresenter presenter, int stageIndex) {
  presenter._stageFlow.setStageIndex(stageIndex);
  presenter._resetBatchimActivityMode();
  unawaited(
    presenter.consonantController.loadForTeachingStages(
      _consonantStagesForStageIndex(presenter.stageIndex),
    ),
  );
  unawaited(_syncFinalConsonantsForStage(presenter));
}

Future<void> _syncFinalConsonantsForStage(HangulPresenter presenter) async {
  if (presenter.isBatchimStage) {
    await presenter._finalConsonantController.loadBatchimBasics();
    presenter.setTerminatingActive(true);
    presenter.enforceAnchorPolicyForStage();
    _skipUnavailableFinalSelections(
      presenter,
      forward: true,
    );
    return;
  }
  presenter._finalConsonantController.clear();
  presenter.setTerminatingActive(false);
  presenter.enforceAnchorPolicyForStage();
}

void _onNextTerminatingConsonant(HangulPresenter presenter) {
  presenter._finalConsonantController.next();
  _skipUnavailableFinalSelections(
    presenter,
    forward: true,
  );
  if (presenter.terminatingAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
}

void _onPreviousTerminatingConsonant(HangulPresenter presenter) {
  presenter._finalConsonantController.previous();
  _skipUnavailableFinalSelections(
    presenter,
    forward: false,
  );
  if (presenter.terminatingAnchorSelected) {
    presenter._stageFlow.resetPlayState();
  }
}

List<String> _consonantStagesForStageIndex(int stageIndex) {
  if (stageIndex >= 3) {
    return const ['base', 'aspirated'];
  }
  return const ['base'];
}
