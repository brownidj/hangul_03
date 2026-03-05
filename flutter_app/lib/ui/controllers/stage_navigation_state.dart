import 'horizontal_vowel_controller.dart';
import 'vertical_vowel_controller.dart';
import '../services/hangul_ui_service.dart';
import 'stage_controller.dart';

enum StageNavigationPanel {
  vertical,
  horizontal,
}

class StageNavigationState {
  bool verticalVowelActive = false;
  bool horizontalVowelActive = false;
  bool stage1NavEnabled = false;
  bool playHasBeenClicked = false;
  bool autoActivatedVerticalVowels = false;
  bool autoActivatedHorizontalVowels = false;
  String lastConsonant = '';
  StageNavigationPanel stage1Panel = StageNavigationPanel.vertical;

  void resetForStageChange() {
    stage1Panel = StageNavigationPanel.vertical;
    stage1NavEnabled = false;
    playHasBeenClicked = false;
    autoActivatedVerticalVowels = false;
    autoActivatedHorizontalVowels = false;
    verticalVowelActive = false;
    horizontalVowelActive = false;
  }

  void resetForControlScopeChange() {
    stage1NavEnabled = false;
    playHasBeenClicked = false;
  }

  void handleConsonantChanged(String current) {
    if (lastConsonant.isEmpty) {
      lastConsonant = current;
      return;
    }
    if (current != lastConsonant) {
      lastConsonant = current;
      stage1NavEnabled = false;
      playHasBeenClicked = false;
    }
  }

  void autoActivateVowels({
    required VerticalVowelController verticalController,
    required HorizontalVowelController horizontalController,
  }) {
    if (!autoActivatedVerticalVowels &&
        verticalController.state == VerticalVowelLoadState.ready) {
      verticalVowelActive = verticalController.hasVowels;
      if (verticalVowelActive) {
        horizontalVowelActive = false;
        stage1Panel = StageNavigationPanel.vertical;
      }
      autoActivatedVerticalVowels = true;
    }
    if (!autoActivatedHorizontalVowels &&
        horizontalController.state == HorizontalVowelLoadState.ready) {
      horizontalVowelActive = false;
      autoActivatedHorizontalVowels = true;
    }
  }

  void onPlayTapped(String consonant) {
    if (!stage1NavEnabled) {
      stage1NavEnabled = true;
      lastConsonant = consonant;
    }
    if (!playHasBeenClicked) {
      playHasBeenClicked = true;
    }
  }

  void onNextVerticalVowel(HangulUIService uiService) {
    final bool wrapped = uiService.onNextVerticalVowel();
    if (wrapped) {
      verticalVowelActive = false;
      horizontalVowelActive = true;
      stage1Panel = StageNavigationPanel.horizontal;
      uiService.resetHorizontalVowelsToFirst();
    }
  }

  void onPreviousVerticalVowel(HangulUIService uiService) {
    uiService.onPreviousVerticalVowel();
  }

  void onNextHorizontalVowel(HangulUIService uiService) {
    final bool wrapped = uiService.onNextHorizontalVowel();
    if (wrapped) {
      horizontalVowelActive = false;
      verticalVowelActive = true;
      stage1Panel = StageNavigationPanel.vertical;
      uiService.resetVerticalVowelsToFirst();
    }
  }

  void onPreviousHorizontalVowel(HangulUIService uiService) {
    uiService.onPreviousHorizontalVowel();
  }

  void onNextStage1(HangulUIService uiService) {
    if (!stage1NavEnabled) {
      return;
    }
    if (stage1Panel == StageNavigationPanel.vertical) {
      onNextVerticalVowel(uiService);
    } else {
      onNextHorizontalVowel(uiService);
    }
  }

  void onPreviousStage1(HangulUIService uiService) {
    if (!stage1NavEnabled) {
      return;
    }
    if (stage1Panel == StageNavigationPanel.vertical) {
      final bool wrapped = uiService.onPreviousVerticalVowel();
      if (wrapped) {
        verticalVowelActive = false;
        horizontalVowelActive = true;
        stage1Panel = StageNavigationPanel.horizontal;
        uiService.resetHorizontalVowelsToLast();
      }
    } else {
      final bool wrapped = uiService.onPreviousHorizontalVowel();
      if (wrapped) {
        horizontalVowelActive = false;
        verticalVowelActive = true;
        stage1Panel = StageNavigationPanel.vertical;
        uiService.resetVerticalVowelsToLast();
      }
    }
  }

  bool onPreviousStage({
    required StageController stageController,
    required VerticalVowelController verticalController,
    required HorizontalVowelController horizontalController,
  }) {
    if (!stageController.previous()) {
      return false;
    }
    resetForStageChange();
    _reloadStageVowels(stageController, verticalController, horizontalController);
    return true;
  }

  bool onNextStage({
    required StageController stageController,
    required VerticalVowelController verticalController,
    required HorizontalVowelController horizontalController,
  }) {
    if (!stageController.next()) {
      return false;
    }
    resetForStageChange();
    _reloadStageVowels(stageController, verticalController, horizontalController);
    return true;
  }

  void onStageChanged({
    required StageController stageController,
    required VerticalVowelController verticalController,
    required HorizontalVowelController horizontalController,
  }) {
    resetForStageChange();
    _reloadStageVowels(stageController, verticalController, horizontalController);
  }

  void onNextStage1WithPlay(
    HangulUIService uiService, {
    required bool leadingActive,
  }) {
    onNextStage1(uiService);
    if (playHasBeenClicked) {
      uiService.onPlayTapped(
        leadingActive: leadingActive,
        verticalVowelActive: verticalVowelActive,
        horizontalVowelActive: horizontalVowelActive,
      );
    }
  }

  void onPreviousStage1WithPlay(
    HangulUIService uiService, {
    required bool leadingActive,
  }) {
    onPreviousStage1(uiService);
    if (playHasBeenClicked) {
      uiService.onPlayTapped(
        leadingActive: leadingActive,
        verticalVowelActive: verticalVowelActive,
        horizontalVowelActive: horizontalVowelActive,
      );
    }
  }

  void _reloadStageVowels(
    StageController stageController,
    VerticalVowelController verticalController,
    HorizontalVowelController horizontalController,
  ) {
    final List<int> stages = stageController.teachingStages;
    verticalController.loadForStages(stages);
    horizontalController.loadForStages(stages);
  }
}
