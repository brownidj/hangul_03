import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/audio_selection.dart';
import '../../domain/accent.dart';
import '../../domain/hangul_errors.dart';
import '../../infra/consonant_yaml_loader.dart';
import '../../infra/final_yaml_loader.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/settings_store.dart';
import '../../infra/vowel_yaml_loader.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/consonant_controller.dart';
import '../controllers/final_consonant_controller.dart';
import '../controllers/pronunciation_hint_controller.dart';
import '../controllers/anchor_toggle_controller.dart';
import '../controllers/control_scope_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/stage_flow_controller.dart';
import '../controllers/vertical_vowel_controller.dart';
import '../controllers/play_flow_controller.dart';
import '../controllers/panel_activation_controller.dart';
import '../coordinators/hangul_coordinator.dart';
import '../coordinators/hangul_state_coordinator.dart';
import '../services/hangul_glyph_service.dart';
import '../services/hangul_ui_service.dart';
import '../control_scope.dart';

part 'hangul_presenter_settings_actions.dart';
part 'hangul_presenter_interaction_actions.dart';

enum BatchimActivityMode {
  learn,
  exerciseA,
  exerciseB,
  exerciseC,
}

class BatchimExerciseAQuestion {
  const BatchimExerciseAQuestion({
    required this.prompt,
    required this.words,
    required this.sameFinalSound,
    required this.explanation,
  });

  final String prompt;
  final List<String> words;
  final bool sameFinalSound;
  final String explanation;
}

class BatchimExerciseBQuestion {
  const BatchimExerciseBQuestion({
    required this.word,
    required this.correctBucket,
  });

  final String word;
  final String correctBucket;
}

class BatchimExerciseCQuestion {
  const BatchimExerciseCQuestion({
    required this.leftWord,
    required this.rightWord,
    required this.targetEnding,
    required this.correctSide,
    required this.explanation,
  });

  final String leftWord;
  final String rightWord;
  final String targetEnding;
  final int correctSide;
  final String explanation;
}

const List<BatchimExerciseAQuestion> _batchimExerciseAQuestions =
    <BatchimExerciseAQuestion>[
  BatchimExerciseAQuestion(
    prompt: 'Do these end with the same final sound?',
    words: ['옷', '낮', '꽃', '빛'],
    sameFinalSound: true,
    explanation:
        'Yes. In final position, these neutralize to the ㄷ-family clipped [t̚] ending.',
  ),
  BatchimExerciseAQuestion(
    prompt: 'Do these end with the same final sound?',
    words: ['국', '굴'],
    sameFinalSound: false,
    explanation: 'No. 국 ends in ㄱ-final [k̚], while 굴 ends in ㄹ-final [l].',
  ),
  BatchimExerciseAQuestion(
    prompt: 'Do these end with the same final sound?',
    words: ['밥', '갑'],
    sameFinalSound: true,
    explanation: 'Yes. Both end in the ㅂ-final clipped [p̚] sound.',
  ),
];

const List<BatchimExerciseBQuestion> _batchimExerciseBQuestions =
    <BatchimExerciseBQuestion>[
  BatchimExerciseBQuestion(word: '국', correctBucket: 'ㄱ'),
  BatchimExerciseBQuestion(word: '눈', correctBucket: 'ㄴ'),
  BatchimExerciseBQuestion(word: '옷', correctBucket: 'ㄷ'),
  BatchimExerciseBQuestion(word: '발', correctBucket: 'ㄹ'),
  BatchimExerciseBQuestion(word: '밤', correctBucket: 'ㅁ'),
  BatchimExerciseBQuestion(word: '밥', correctBucket: 'ㅂ'),
  BatchimExerciseBQuestion(word: '강', correctBucket: 'ㅇ'),
];

const List<BatchimExerciseCQuestion> _batchimExerciseCQuestions =
    <BatchimExerciseCQuestion>[
  BatchimExerciseCQuestion(
    leftWord: '밤',
    rightWord: '밥',
    targetEnding: 'm',
    correctSide: 0,
    explanation: '밤 ends with ㅁ-final [m]. 밥 ends with ㅂ-final [p̚].',
  ),
  BatchimExerciseCQuestion(
    leftWord: '강',
    rightWord: '감',
    targetEnding: 'ng',
    correctSide: 0,
    explanation: '강 ends with ㅇ-final [ŋ]. 감 ends with ㅁ-final [m].',
  ),
  BatchimExerciseCQuestion(
    leftWord: '밥',
    rightWord: '박',
    targetEnding: 'clipped p',
    correctSide: 0,
    explanation: '밥 ends with ㅂ-final [p̚]. 박 ends with ㄱ-final [k̚].',
  ),
  BatchimExerciseCQuestion(
    leftWord: '옷',
    rightWord: '온',
    targetEnding: 'clipped t',
    correctSide: 0,
    explanation: '옷 ends in the ㄷ-family [t̚]. 온 ends with ㄴ-final [n].',
  ),
];

const List<String> _batchimBuckets = <String>[
  'ㄱ',
  'ㄴ',
  'ㄷ',
  'ㄹ',
  'ㅁ',
  'ㅂ',
  'ㅇ'
];

class HangulPresenter extends ChangeNotifier {
  HangulPresenter({
    required this.verticalVowelController,
    required this.consonantController,
    required this.horizontalVowelController,
    required this.uiService,
    required this.audioSelection,
    required SyllableYamlLoader syllableLoader,
    required ConsonantYamlLoader consonantLoader,
    required VowelYamlLoader vowelLoader,
    required SettingsStore settingsStore,
    FinalConsonantController? finalConsonantController,
  }) {
    _syllableLoader = syllableLoader;
    _glyphService = HangulGlyphService(loader: _syllableLoader);
    _settingsStore = settingsStore;
    _anchorToggleController = AnchorToggleController(
      settingsStore: _settingsStore,
    );
    _finalConsonantController = finalConsonantController ??
        FinalConsonantController(loader: const FinalYamlLoader());
    _stageFlow = StageFlowController(
      verticalController: verticalVowelController,
      horizontalController: horizontalVowelController,
      uiService: uiService,
    );
    _controlScopeController = ControlScopeController(
      settingsStore: _settingsStore,
      anchorToggleController: _anchorToggleController,
      onScopeReset: _stageFlow.resetForControlScopeChange,
    );
    _pronunciationHintController = PronunciationHintController(
      consonantLoader: consonantLoader,
      vowelLoader: vowelLoader,
      syllableLoader: syllableLoader,
    );
    _settingsController = SettingsController(
      settingsStore: _settingsStore,
      audioSelection: audioSelection,
      pronunciationHintController: _pronunciationHintController,
    );
    _stateCoordinator = HangulStateCoordinator(
      stageFlow: _stageFlow,
      consonantController: consonantController,
      verticalVowelController: verticalVowelController,
      horizontalVowelController: horizontalVowelController,
      pronunciationHintController: _pronunciationHintController,
      glyphService: _glyphService,
      onGlyphUpdated: (glyph) => _hangulGlyph = glyph,
      onStateUpdated: notifyListeners,
      isTerminatingActive: () => _panelActivationController.terminatingActive,
      selectedFinalConsonant: () =>
          _finalConsonantController.currentFinalConsonant,
    );
    _playFlow = PlayFlowController(
      stageFlow: _stageFlow,
      uiService: uiService,
    );
    _panelActivationController = PanelActivationController();
    _coordinator = HangulCoordinator.presenter(
      consonantController: consonantController,
      verticalVowelController: verticalVowelController,
      horizontalVowelController: horizontalVowelController,
      anchorToggleController: _anchorToggleController,
      controlScopeController: _controlScopeController,
      stageFlowController: _stageFlow,
      pronunciationHintController: _pronunciationHintController,
      stateCoordinator: _stateCoordinator,
      playFlowController: _playFlow,
      panelActivationController: _panelActivationController,
      onAnyChange: notifyListeners,
    );
    _coordinator.bind();
    _finalConsonantController.addListener(_onFinalConsonantChanged);
  }

  final VerticalVowelController verticalVowelController;
  final ConsonantController consonantController;
  final HorizontalVowelController horizontalVowelController;
  final HangulUIService uiService;
  final AudioSelection audioSelection;
  late final SyllableYamlLoader _syllableLoader;
  late final HangulGlyphService _glyphService;
  late final SettingsStore _settingsStore;
  late final AnchorToggleController _anchorToggleController;
  late final ControlScopeController _controlScopeController;
  late final PronunciationHintController _pronunciationHintController;
  late final SettingsController _settingsController;
  late final HangulStateCoordinator _stateCoordinator;
  late final PlayFlowController _playFlow;
  late final HangulCoordinator _coordinator;
  late final PanelActivationController _panelActivationController;
  late final StageFlowController _stageFlow;
  late final FinalConsonantController _finalConsonantController;
  String _hangulGlyph = '';
  BatchimActivityMode _batchimActivityMode = BatchimActivityMode.exerciseA;
  int _exerciseAIndex = 0;
  int _exerciseBIndex = 0;
  int _exerciseCIndex = 0;
  String _exerciseFeedback = '';
  bool? _exerciseCorrect;

  bool get leadingActive => _panelActivationController.leadingActive;
  bool get verticalVowelActive => _stageFlow.verticalVowelActive;
  bool get horizontalVowelActive => _stageFlow.horizontalVowelActive;
  bool get terminatingActive => _panelActivationController.terminatingActive;
  bool get leadingAnchorSelected => _anchorToggleController.leadingSelected;
  bool get verticalVowelAnchorSelected =>
      _anchorToggleController.verticalVowelSelected;
  bool get horizontalVowelAnchorSelected =>
      _anchorToggleController.horizontalVowelSelected;
  bool get terminatingAnchorSelected =>
      _anchorToggleController.terminatingSelected;

  bool get isLoading =>
      verticalVowelController.state == VerticalVowelLoadState.loading ||
      consonantController.state == ConsonantLoadState.loading ||
      horizontalVowelController.state == HorizontalVowelLoadState.loading ||
      verticalVowelController.state == VerticalVowelLoadState.idle ||
      consonantController.state == ConsonantLoadState.idle ||
      horizontalVowelController.state == HorizontalVowelLoadState.idle;

  bool get hasError =>
      verticalVowelController.state == VerticalVowelLoadState.error ||
      consonantController.state == ConsonantLoadState.error ||
      horizontalVowelController.state == HorizontalVowelLoadState.error;

  String get errorMessage =>
      _mapError(verticalVowelController.error) ??
      _mapError(consonantController.error) ??
      _mapError(horizontalVowelController.error) ??
      'Error';

  String get consonantGlyph => consonantController.currentConsonant;
  String get verticalVowelGlyph => verticalVowelController.currentVowel;
  String get horizontalVowelGlyph => horizontalVowelController.currentVowel;
  String get terminatingConsonantGlyph =>
      _finalConsonantController.currentFinalConsonant;
  String get hangulGlyph => _hangulGlyph;
  String get consonantHintText =>
      _pronunciationHintController.consonantHintText;
  String get syllableHintText => _pronunciationHintController.syllableHintText;
  String get vowelHintText => _pronunciationHintController.vowelHintText;
  String get terminatingHintText =>
      _pronunciationHintController.terminatingHintText;
  Accent get accent => _pronunciationHintController.accent;
  ControlScope get controlScope => _controlScopeController.scope;
  bool get stage1NavEnabled => _stageFlow.stage1NavEnabled;
  bool get playHasBeenClicked => _stageFlow.playHasBeenClicked;
  int get wpm => audioSelection.selectedWpm;
  int get stageIndex => _stageFlow.stageIndex;
  List<String> get stageNames => _stageFlow.stageNames;
  String get stageName => _stageFlow.stageName;
  bool get stagePreviousEnabled => _stageFlow.stagePreviousEnabled;
  bool get stageNextEnabled => _stageFlow.stageNextEnabled;
  bool get includeSpecialSyllables => _glyphService.includeSpecialSyllables;
  bool get isBatchimStage => stageIndex >= 8;
  bool get isBatchimBasicsStage1 => stageIndex == 8;
  bool get isBatchimBasicsStage2 => stageIndex == 9;
  bool get leadingAnchorEnabled => !isBatchimBasicsStage1;
  BatchimActivityMode get batchimActivityMode => _batchimActivityMode;
  List<BatchimActivityMode> get batchimActivityModes =>
      BatchimActivityMode.values;
  BatchimExerciseAQuestion get exerciseAQuestion =>
      _batchimExerciseAQuestions[_exerciseAIndex];
  BatchimExerciseBQuestion get exerciseBQuestion =>
      _batchimExerciseBQuestions[_exerciseBIndex];
  BatchimExerciseCQuestion get exerciseCQuestion =>
      _batchimExerciseCQuestions[_exerciseCIndex];
  List<String> get batchimBuckets => _batchimBuckets;
  String get exerciseFeedback => _exerciseFeedback;
  bool? get exerciseCorrect => _exerciseCorrect;
  int get exerciseIndex {
    return switch (_batchimActivityMode) {
      BatchimActivityMode.exerciseA => _exerciseAIndex,
      BatchimActivityMode.exerciseB => _exerciseBIndex,
      BatchimActivityMode.exerciseC => _exerciseCIndex,
      BatchimActivityMode.learn => 0,
    };
  }

  int get exerciseCount {
    return switch (_batchimActivityMode) {
      BatchimActivityMode.exerciseA => _batchimExerciseAQuestions.length,
      BatchimActivityMode.exerciseB => _batchimExerciseBQuestions.length,
      BatchimActivityMode.exerciseC => _batchimExerciseCQuestions.length,
      BatchimActivityMode.learn => 0,
    };
  }

  bool get playEnabled =>
      leadingActive ||
      _stageFlow.verticalVowelActive ||
      _stageFlow.horizontalVowelActive;

  void setLeadingActive(bool value) {
    _panelActivationController.setLeadingActive(value);
  }

  void setVerticalVowelActive(bool value) {
    _stageFlow.setVerticalVowelActive(value);
  }

  void setHorizontalVowelActive(bool value) {
    _stageFlow.setHorizontalVowelActive(value);
  }

  void toggleLeadingAnchor() {
    if (!leadingAnchorEnabled) {
      return;
    }
    _anchorToggleController.toggleLeading();
  }

  void toggleVerticalVowelAnchor() {
    if (isBatchimStage) {
      return;
    }
    _anchorToggleController.toggleVerticalVowel();
  }

  void toggleHorizontalVowelAnchor() {
    if (isBatchimStage) {
      return;
    }
    _anchorToggleController.toggleHorizontalVowel();
  }

  void toggleTerminatingAnchor() {
    _anchorToggleController.toggleTerminating();
  }

  void setTerminatingActive(bool value) {
    _panelActivationController.setTerminatingActive(value);
    if (!value) {
      _anchorToggleController.clearTerminating();
    }
  }

  void setWpm(int wpm) => _setWpm(this, wpm);

  void setAccent(Accent value) => _setAccent(this, value);

  void setControlScope(ControlScope scope) => _setControlScope(this, scope);
  void setIncludeSpecialSyllables(bool include) =>
      _setIncludeSpecialSyllables(this, include);
  void setBatchimActivityMode(BatchimActivityMode mode) {
    if (_batchimActivityMode == mode) {
      return;
    }
    _batchimActivityMode = mode;
    _exerciseFeedback = '';
    _exerciseCorrect = null;
    notifyListeners();
  }

  String batchimActivityLabel(BatchimActivityMode mode) {
    return switch (mode) {
      BatchimActivityMode.learn => 'Exercises',
      BatchimActivityMode.exerciseA => 'A: Same sound',
      BatchimActivityMode.exerciseB => 'B: 7 endings',
      BatchimActivityMode.exerciseC => 'C: Minimal pairs',
    };
  }

  void nextBatchimExerciseItem() {
    switch (_batchimActivityMode) {
      case BatchimActivityMode.exerciseA:
        _exerciseAIndex =
            (_exerciseAIndex + 1) % _batchimExerciseAQuestions.length;
      case BatchimActivityMode.exerciseB:
        _exerciseBIndex =
            (_exerciseBIndex + 1) % _batchimExerciseBQuestions.length;
      case BatchimActivityMode.exerciseC:
        _exerciseCIndex =
            (_exerciseCIndex + 1) % _batchimExerciseCQuestions.length;
      case BatchimActivityMode.learn:
        return;
    }
    _exerciseFeedback = '';
    _exerciseCorrect = null;
    notifyListeners();
  }

  void previousBatchimExerciseItem() {
    switch (_batchimActivityMode) {
      case BatchimActivityMode.exerciseA:
        _exerciseAIndex =
            (_exerciseAIndex - 1 + _batchimExerciseAQuestions.length) %
                _batchimExerciseAQuestions.length;
      case BatchimActivityMode.exerciseB:
        _exerciseBIndex =
            (_exerciseBIndex - 1 + _batchimExerciseBQuestions.length) %
                _batchimExerciseBQuestions.length;
      case BatchimActivityMode.exerciseC:
        _exerciseCIndex =
            (_exerciseCIndex - 1 + _batchimExerciseCQuestions.length) %
                _batchimExerciseCQuestions.length;
      case BatchimActivityMode.learn:
        return;
    }
    _exerciseFeedback = '';
    _exerciseCorrect = null;
    notifyListeners();
  }

  void submitExerciseAAnswer(bool sameFinalSound) {
    final bool correct = sameFinalSound == exerciseAQuestion.sameFinalSound;
    _exerciseCorrect = correct;
    _exerciseFeedback =
        '${correct ? 'Correct.' : 'Not quite.'} ${exerciseAQuestion.explanation}';
    notifyListeners();
  }

  void submitExerciseBAnswer(String selectedBucket) {
    final bool correct = selectedBucket == exerciseBQuestion.correctBucket;
    _exerciseCorrect = correct;
    _exerciseFeedback = correct
        ? 'Correct. ${exerciseBQuestion.word} ends in the ${exerciseBQuestion.correctBucket}-final bucket.'
        : 'Not quite. ${exerciseBQuestion.word} ends in the ${exerciseBQuestion.correctBucket}-final bucket.';
    notifyListeners();
  }

  void submitExerciseCAnswer(int side) {
    final bool correct = side == exerciseCQuestion.correctSide;
    _exerciseCorrect = correct;
    _exerciseFeedback =
        '${correct ? 'Correct.' : 'Not quite.'} ${exerciseCQuestion.explanation}';
    notifyListeners();
  }

  void applySettings({
    required int wpm,
    required Accent accent,
    ControlScope? controlScope,
    bool? leadingAnchorSelected,
    bool? verticalVowelAnchorSelected,
    bool? horizontalVowelAnchorSelected,
    bool? terminatingAnchorSelected,
    bool? includeSpecialSyllables,
  }) =>
      _applySettings(
        this,
        wpm: wpm,
        accent: accent,
        controlScope: controlScope,
        leadingAnchorSelected: leadingAnchorSelected,
        verticalVowelAnchorSelected: verticalVowelAnchorSelected,
        horizontalVowelAnchorSelected: horizontalVowelAnchorSelected,
        terminatingAnchorSelected: terminatingAnchorSelected,
        includeSpecialSyllables: includeSpecialSyllables,
      );

  void onNextConsonant() => _onNextConsonant(this);

  void onPreviousConsonant() => _onPreviousConsonant(this);

  void onPreviousStage() => _onPreviousStage(this);

  void onNextStage() => _onNextStage(this);

  void onSelectStage(int stageIndex) => _onSelectStage(this, stageIndex);

  void onNextVerticalVowel() => _onNextVerticalVowel(this);

  void onPreviousVerticalVowel() => _onPreviousVerticalVowel(this);

  void onNextHorizontalVowel() => _onNextHorizontalVowel(this);

  void onPreviousHorizontalVowel() => _onPreviousHorizontalVowel(this);

  void onNextTerminatingConsonant() => _onNextTerminatingConsonant(this);

  void onPreviousTerminatingConsonant() =>
      _onPreviousTerminatingConsonant(this);

  void onPlayTapped() => _onPlayTapped(this);

  void onNextStage1() => _onNextStage1(this);

  void onPreviousStage1() => _onPreviousStage1(this);

  void restoreStageIndex(int stageIndex) =>
      _restoreStageIndex(this, stageIndex);

  String? _mapError(HangulError? error) {
    return switch (error?.code) {
      null => null,
      HangulErrorCode.assetMissing => 'Missing audio or data asset.',
      HangulErrorCode.invalidFormat => 'Invalid data format.',
      HangulErrorCode.emptyDataset => 'No data available.',
      HangulErrorCode.unknown => 'Unexpected error.',
    };
  }

  @override
  void dispose() {
    _coordinator.unbind();
    _finalConsonantController.removeListener(_onFinalConsonantChanged);
    _finalConsonantController.dispose();
    _anchorToggleController.dispose();
    _controlScopeController.dispose();
    _stageFlow.dispose();
    super.dispose();
  }

  void _onFinalConsonantChanged() {
    _coordinator.onInputsChanged(leadingActive: leadingActive);
  }

  void _resetBatchimActivityMode() {
    _batchimActivityMode = isBatchimStage
        ? BatchimActivityMode.exerciseA
        : BatchimActivityMode.learn;
    _exerciseAIndex = 0;
    _exerciseBIndex = 0;
    _exerciseCIndex = 0;
    _exerciseFeedback = '';
    _exerciseCorrect = null;
  }

  void enforceAnchorPolicyForStage() {
    if (isBatchimBasicsStage1) {
      _anchorToggleController.applySelections(
        leadingSelected: false,
        verticalVowelSelected: false,
        horizontalVowelSelected: false,
        terminatingSelected: true,
      );
      return;
    }
    if (isBatchimBasicsStage2) {
      _anchorToggleController.applySelections(
        leadingSelected: true,
        verticalVowelSelected: false,
        horizontalVowelSelected: false,
        terminatingSelected: true,
      );
      return;
    }
    if (!isBatchimStage) {
      _anchorToggleController.clearTerminating();
    }
  }
}
