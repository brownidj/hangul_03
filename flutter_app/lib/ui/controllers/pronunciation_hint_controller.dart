import 'package:flutter/foundation.dart';

import '../../domain/accent.dart';
import '../../domain/final_sound_set.dart';
import '../../infra/consonant_yaml_loader.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/vowel_yaml_loader.dart';

class PronunciationHintController extends ChangeNotifier {
  PronunciationHintController({
    required ConsonantYamlLoader consonantLoader,
    required VowelYamlLoader vowelLoader,
    required SyllableYamlLoader syllableLoader,
    Accent accent = Accent.british,
  })  : _consonantLoader = consonantLoader,
        _vowelLoader = vowelLoader,
        _syllableLoader = syllableLoader,
        _accent = accent;

  final ConsonantYamlLoader _consonantLoader;
  final VowelYamlLoader _vowelLoader;
  final SyllableYamlLoader _syllableLoader;
  Accent _accent;
  String _consonantHintText = '';
  String _vowelHintText = '';
  String _syllableHintText = '';
  String _terminatingHintText = '';
  Map<String, String>? _consonantPronunciations;
  Map<String, String>? _vowelPronunciations;
  Map<String, String>? _vowelRomanizationByGlyph;
  Map<String, String>? _syllableTransliterations;
  bool _pronunciationsLoading = false;

  bool _leadingActive = false;
  bool _vowelActive = false;
  bool _horizontalVowelActive = false;
  bool _terminatingActive = false;
  String _consonant = '';
  String _verticalVowel = '';
  String _horizontalVowel = '';
  String _finalConsonant = '';

  String get consonantHintText => _consonantHintText;
  String get syllableHintText => _syllableHintText;
  String get vowelHintText => _vowelHintText;
  String get terminatingHintText => _terminatingHintText;
  Accent get accent => _accent;
  static const Map<String, String> _bucketLearnerHint = {
    'ㄱ': 'clipped k',
    'ㄴ': 'n',
    'ㄷ': 'clipped t',
    'ㄹ': 'l',
    'ㅁ': 'm',
    'ㅂ': 'clipped p',
    'ㅇ': 'ng',
  };

  void setAccent(Accent value) {
    if (_accent == value) {
      return;
    }
    _accent = value;
    _consonantPronunciations = null;
    _vowelPronunciations = null;
    _vowelRomanizationByGlyph = null;
    _syllableTransliterations = null;
    _refreshHints();
  }

  void updateContext({
    required bool leadingActive,
    required bool vowelActive,
    required bool horizontalVowelActive,
    required String consonant,
    required String verticalVowel,
    required String horizontalVowel,
    bool terminatingActive = false,
    String finalConsonant = '',
  }) {
    _leadingActive = leadingActive;
    _vowelActive = vowelActive;
    _horizontalVowelActive = horizontalVowelActive;
    _consonant = consonant;
    _verticalVowel = verticalVowel;
    _horizontalVowel = horizontalVowel;
    _terminatingActive = terminatingActive;
    _finalConsonant = finalConsonant;
    _refreshHints();
  }

  void _refreshHints() {
    if (_consonantPronunciations == null ||
        _vowelPronunciations == null ||
        _vowelRomanizationByGlyph == null ||
        _syllableTransliterations == null) {
      _loadPronunciations();
      return;
    }
    _consonantHintText = '';
    _syllableHintText = '';
    _vowelHintText = '';
    _terminatingHintText = '';
    if (_leadingActive) {
      final String? consonantHint = _consonantPronunciations![_consonant];
      if (consonantHint != null && consonantHint.isNotEmpty) {
        _consonantHintText = '${_consonant}: ${_formatHint(consonantHint)}';
      }
    }
    if (_leadingActive && _vowelActive) {
      final String vowel =
          _horizontalVowelActive ? _horizontalVowel : _verticalVowel;
      final String key = (_terminatingActive && _finalConsonant.isNotEmpty)
          ? '$_consonant|$vowel|$_finalConsonant'
          : '$_consonant|$vowel';
      final String? hint = _syllableTransliterations![key];
      if (hint != null && hint.isNotEmpty) {
        _syllableHintText = 'Sounds like: ${_stripClippingParenthetical(hint)}';
      }
    }
    if (_terminatingActive && _finalConsonant.isNotEmpty) {
      final String? bucket =
          FinalSoundSet.finalBucketForWritten(_finalConsonant);
      final String? ipa = FinalSoundSet.finalIpaForWritten(_finalConsonant);
      if (bucket == null || ipa == null) {
        _terminatingHintText = 'Final: $_finalConsonant';
      } else {
        final String learnerHint = _bucketLearnerHint[bucket] ?? bucket;
        _terminatingHintText =
            'Final: $_finalConsonant → $bucket bucket ([$ipa], $learnerHint)';
      }
    }
    if (_vowelActive) {
      final String vowel =
          _horizontalVowelActive ? _horizontalVowel : _verticalVowel;
      final String? vowelHint = _vowelPronunciations![vowel];
      if (vowelHint != null && vowelHint.isNotEmpty) {
        final String formattedHint =
            _stripAccentQualifier(_formatHint(vowelHint));
        final String? romanization = _vowelRomanizationByGlyph?[vowel];
        _vowelHintText = romanization == null || romanization.isEmpty
            ? '$vowel: $formattedHint'
            : "$vowel: '$romanization' $formattedHint";
      }
    }
    notifyListeners();
  }

  Future<void> _loadPronunciations() async {
    if (_pronunciationsLoading) {
      return;
    }
    _pronunciationsLoading = true;
    try {
      final results = await Future.wait([
        _consonantLoader.loadConsonantPronunciations(_accent.key),
        _vowelLoader.loadVowelPronunciations(_accent.key),
        _vowelLoader.loadVowelRomanizationMap(),
        _syllableLoader.loadSyllableTransliterations(_accent.key),
      ]);
      _consonantPronunciations = results[0] as Map<String, String>;
      _vowelPronunciations = results[1] as Map<String, String>;
      _vowelRomanizationByGlyph = results[2] as Map<String, String>;
      _syllableTransliterations = results[3] as Map<String, String>;
      _refreshHints();
    } catch (_) {
      _consonantPronunciations = null;
      _vowelPronunciations = null;
      _vowelRomanizationByGlyph = null;
      _syllableTransliterations = null;
    } finally {
      _pronunciationsLoading = false;
    }
  }

  String _formatHint(String hint) {
    String normalized = hint.trim();
    if (normalized.endsWith('.')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    normalized = normalized.replaceAll("'", '');
    if (normalized.startsWith('as in ')) {
      return normalized;
    }
    final int idx = normalized.indexOf('as in ');
    if (idx >= 0) {
      return normalized.substring(idx);
    }
    return 'as in $normalized';
  }

  String _stripClippingParenthetical(String hint) {
    String normalized = hint.trim();
    normalized = normalized.replaceAll(
      RegExp(r'\s*\([^)]*(clipp|clip|t-like)[^)]*\)', caseSensitive: false),
      '',
    );
    normalized = normalized.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    return normalized;
  }

  String _stripAccentQualifier(String hint) {
    String normalized = hint.trim();
    normalized = normalized.replaceAll(
      RegExp(r',\s*(British|American|Australian)\b', caseSensitive: false),
      '',
    );
    normalized = normalized.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    return normalized;
  }
}
