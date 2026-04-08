part of 'hangul_presenter.dart';

extension HangulPresenterPublicApi on HangulPresenter {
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
}
