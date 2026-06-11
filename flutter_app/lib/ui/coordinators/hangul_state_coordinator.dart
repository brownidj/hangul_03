import '../controllers/consonant_controller.dart';
import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/pronunciation_hint_controller.dart';
import '../controllers/stage_flow_controller.dart';
import '../controllers/vertical_vowel_controller.dart';
import '../services/hangul_glyph_service.dart';

class HangulStateCoordinator {
  HangulStateCoordinator({
    required StageFlowController stageFlow,
    required ConsonantController consonantController,
    required VerticalVowelController verticalVowelController,
    required HorizontalVowelController horizontalVowelController,
    required PronunciationHintController pronunciationHintController,
    required HangulGlyphService glyphService,
    required void Function(String glyph) onGlyphUpdated,
    required void Function() onStateUpdated,
    bool Function()? isTerminatingActive,
    String Function()? selectedFinalConsonant,
  })  : _stageFlow = stageFlow,
        _consonantController = consonantController,
        _verticalVowelController = verticalVowelController,
        _horizontalVowelController = horizontalVowelController,
        _pronunciationHintController = pronunciationHintController,
        _glyphService = glyphService,
        _onGlyphUpdated = onGlyphUpdated,
        _onStateUpdated = onStateUpdated,
        _isTerminatingActive = isTerminatingActive ?? _defaultInactive,
        _selectedFinalConsonant = selectedFinalConsonant ?? _defaultFinal;

  final StageFlowController _stageFlow;
  final ConsonantController _consonantController;
  final VerticalVowelController _verticalVowelController;
  final HorizontalVowelController _horizontalVowelController;
  final PronunciationHintController _pronunciationHintController;
  final HangulGlyphService _glyphService;
  final void Function(String glyph) _onGlyphUpdated;
  final void Function() _onStateUpdated;
  final bool Function() _isTerminatingActive;
  final String Function() _selectedFinalConsonant;

  void onInputsChanged({
    required bool leadingActive,
    bool preservePlayState = false,
  }) {
    _refreshState(
      leadingActive,
      preservePlayState: preservePlayState,
    );
    if (_glyphService.needsCatalog(
      leadingActive: leadingActive,
      verticalVowelActive: _stageFlow.verticalVowelActive,
      horizontalVowelActive: _stageFlow.horizontalVowelActive,
    )) {
      _glyphService.ensureCatalogLoaded().then((_) {
        _refreshState(
          leadingActive,
          preservePlayState: preservePlayState,
        );
      });
    }
  }

  void _refreshState(
    bool leadingActive, {
    required bool preservePlayState,
  }) {
    if (!preservePlayState) {
      _stageFlow.handleConsonantChanged(_consonantController.currentConsonant);
    }
    _stageFlow.autoActivateVowels();

    final String glyph = _glyphService.getGlyph(
      consonant: _consonantController.currentConsonant,
      verticalVowel: _verticalVowelController.currentVowel,
      horizontalVowel: _horizontalVowelController.currentVowel,
      leadingActive: leadingActive,
      verticalVowelActive: _stageFlow.verticalVowelActive,
      horizontalVowelActive: _stageFlow.horizontalVowelActive,
      terminatingActive: _isTerminatingActive(),
      finalConsonant: _selectedFinalConsonant(),
      strictFinalRequired: _isTerminatingActive() && _stageFlow.stageIndex >= 8,
    );
    _onGlyphUpdated(glyph);

    _pronunciationHintController.updateContext(
      leadingActive: leadingActive,
      vowelActive:
          _stageFlow.verticalVowelActive || _stageFlow.horizontalVowelActive,
      horizontalVowelActive: _stageFlow.horizontalVowelActive,
      consonant: _consonantController.currentConsonant,
      verticalVowel: _verticalVowelController.currentVowel,
      horizontalVowel: _horizontalVowelController.currentVowel,
      terminatingActive: _isTerminatingActive(),
      finalConsonant: _selectedFinalConsonant(),
    );
    _onStateUpdated();
  }
}

bool _defaultInactive() => false;

String _defaultFinal() => '';
