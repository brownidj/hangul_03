import '../../domain/play_mode.dart';
import '../../domain/syllable_catalog.dart';
import '../../infra/syllable_yaml_loader.dart';

class HangulGlyphService {
  HangulGlyphService({
    required SyllableYamlLoader loader,
  }) : _loader = loader;

  final SyllableYamlLoader _loader;
  SyllableCatalog? _catalog;
  bool _catalogLoading = false;
  bool _includeSpecialSyllables = false;

  Future<void> ensureCatalogLoaded() async {
    if (_catalog != null || _catalogLoading) {
      return;
    }
    _catalogLoading = true;
    try {
      _catalog = await _loader.loadCatalogWithTags(
        _includeSpecialSyllables
            ? {'allowed', 'special'}
            : SyllableYamlLoader.defaultIncludedTags,
      );
    } on Exception {
      _catalog = null;
    } finally {
      _catalogLoading = false;
    }
  }

  bool get isCatalogReady => _catalog != null;
  bool get includeSpecialSyllables => _includeSpecialSyllables;

  void setIncludeSpecialSyllables(bool include) {
    if (_includeSpecialSyllables == include) {
      return;
    }
    _includeSpecialSyllables = include;
    _catalog = null;
    _catalogLoading = false;
  }

  bool hasAllowedCombination({
    required String consonant,
    required String vowel,
    String? finalConsonant,
    bool strictFinalRequired = false,
  }) {
    if (_catalog == null) {
      return false;
    }
    return _catalog!.hasCombination(
      consonant: consonant,
      vowel: vowel,
      finalConsonant: finalConsonant,
      allowCvFallback: !strictFinalRequired,
    );
  }

  bool needsCatalog({
    required bool leadingActive,
    required bool verticalVowelActive,
    required bool horizontalVowelActive,
  }) {
    if (_catalog != null || _catalogLoading) {
      return false;
    }
    final bool vowelActive = verticalVowelActive || horizontalVowelActive;
    return resolvePlayMode(
          leadingActive: leadingActive,
          vowelActive: vowelActive,
        ) ==
        PlayMode.syllable;
  }

  String getGlyph({
    required String consonant,
    required String verticalVowel,
    required String horizontalVowel,
    required bool leadingActive,
    required bool verticalVowelActive,
    required bool horizontalVowelActive,
    bool terminatingActive = false,
    String finalConsonant = '',
    bool strictFinalRequired = false,
  }) {
    final bool vowelActive = verticalVowelActive || horizontalVowelActive;
    final PlayMode mode = resolvePlayMode(
      leadingActive: leadingActive,
      vowelActive: vowelActive,
    );
    if (mode == PlayMode.syllable) {
      if (_catalog == null) {
        return '';
      }
      final String vowel =
          horizontalVowelActive ? horizontalVowel : verticalVowel;
      return _catalog!.glyphFor(
            consonant: consonant,
            vowel: vowel,
            finalConsonant: terminatingActive && finalConsonant.isNotEmpty
                ? finalConsonant
                : null,
            allowCvFallback: !strictFinalRequired,
          ) ??
          '';
    }
    if (mode == PlayMode.leadingOnly) {
      return consonant;
    }
    if (mode == PlayMode.vowelOnly) {
      return horizontalVowelActive ? horizontalVowel : verticalVowel;
    }
    return '';
  }
}
