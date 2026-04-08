import 'package:flutter/foundation.dart';

import '../../domain/teaching_stage.dart';
import '../services/hangul_ui_service.dart';
import 'horizontal_vowel_controller.dart';
import 'stage_controller.dart';
import 'stage_navigation_state.dart';
import 'vertical_vowel_controller.dart';

class StageFlowController extends ChangeNotifier {
  StageFlowController({
    required VerticalVowelController verticalController,
    required HorizontalVowelController horizontalController,
    required HangulUIService uiService,
    List<TeachingStage> stages = const [
      TeachingStage(name: "1) Let's start!", teachingStages: [1]),
      TeachingStage(name: '2) More stems', teachingStages: [1, 2]),
      TeachingStage(name: '3) Brightened vowels', teachingStages: [1, 2, 3]),
      TeachingStage(name: '4) More base consonants', teachingStages: [1, 2, 3]),
      TeachingStage(name: '5) Y-vowels (1)', teachingStages: [1, 2, 3, 5]),
      TeachingStage(name: '6) Y-vowels (2)', teachingStages: [1, 2, 3, 5, 6]),
      TeachingStage(
          name: '7) W-compounds (1)', teachingStages: [1, 2, 3, 5, 6, 7]),
      TeachingStage(
          name: '8) W-compounds (2)', teachingStages: [1, 2, 3, 5, 6, 7, 8]),
      TeachingStage(
          name: '9) Batchim basics (1)', teachingStages: [1, 2, 3, 5, 6, 7, 8]),
      TeachingStage(
          name: '10) Batchim basics (2)',
          teachingStages: [1, 2, 3, 5, 6, 7, 8]),
    ],
  })  : _verticalController = verticalController,
        _horizontalController = horizontalController,
        _uiService = uiService,
        _stageController = StageController(stages: stages) {
    _stageController.addListener(_onStageChanged);
  }

  final VerticalVowelController _verticalController;
  final HorizontalVowelController _horizontalController;
  final HangulUIService _uiService;
  final StageController _stageController;
  final StageNavigationState _nav = StageNavigationState();

  bool get verticalVowelActive => _nav.verticalVowelActive;
  bool get horizontalVowelActive => _nav.horizontalVowelActive;
  bool get stage1NavEnabled => _nav.stage1NavEnabled;
  bool get playHasBeenClicked => _nav.playHasBeenClicked;

  int get stageIndex => _stageController.stageIndex;
  List<String> get stageNames => _stageController.stageNames;
  String get stageName => _stageController.stageName;
  bool get stagePreviousEnabled => _stageController.hasPrevious;
  bool get stageNextEnabled => _stageController.hasNext;

  void resetForControlScopeChange() {
    _nav.resetForControlScopeChange();
    notifyListeners();
  }

  void resetPlayState() {
    _nav.resetForControlScopeChange();
    notifyListeners();
  }

  void setVerticalVowelActive(bool value) {
    if (_nav.verticalVowelActive == value) {
      return;
    }
    _nav.verticalVowelActive = value;
    notifyListeners();
  }

  void setHorizontalVowelActive(bool value) {
    if (_nav.horizontalVowelActive == value) {
      return;
    }
    _nav.horizontalVowelActive = value;
    notifyListeners();
  }

  void handleConsonantChanged(String consonant) {
    _nav.handleConsonantChanged(consonant);
  }

  void autoActivateVowels() {
    _nav.autoActivateVowels(
      verticalController: _verticalController,
      horizontalController: _horizontalController,
    );
  }

  void onPlayTapped(String consonant) {
    _nav.onPlayTapped(consonant);
    notifyListeners();
  }

  bool onNextStage() {
    final changed = _nav.onNextStage(
      stageController: _stageController,
      verticalController: _verticalController,
      horizontalController: _horizontalController,
    );
    if (changed) {
      notifyListeners();
    }
    return changed;
  }

  bool onPreviousStage() {
    final changed = _nav.onPreviousStage(
      stageController: _stageController,
      verticalController: _verticalController,
      horizontalController: _horizontalController,
    );
    if (changed) {
      notifyListeners();
    }
    return changed;
  }

  bool setStageIndex(int index) {
    return _stageController.setStageIndex(index);
  }

  void onNextStage1() {
    _nav.onNextStage1(_uiService);
    notifyListeners();
  }

  void onPreviousStage1() {
    _nav.onPreviousStage1(_uiService);
    notifyListeners();
  }

  void onNextVerticalVowel() {
    _nav.onNextVerticalVowel(_uiService);
    notifyListeners();
  }

  void onPreviousVerticalVowel() {
    _nav.onPreviousVerticalVowel(_uiService);
  }

  void onNextHorizontalVowel() {
    _nav.onNextHorizontalVowel(_uiService);
    notifyListeners();
  }

  void onPreviousHorizontalVowel() {
    _nav.onPreviousHorizontalVowel(_uiService);
  }

  void _onStageChanged() {
    _nav.onStageChanged(
      stageController: _stageController,
      verticalController: _verticalController,
      horizontalController: _horizontalController,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _stageController.removeListener(_onStageChanged);
    super.dispose();
  }
}
