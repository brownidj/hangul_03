import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';
import 'yaml_loader_error_mapper.dart';

class VowelYamlLoader {
  const VowelYamlLoader();

  static const Map<int, String> _stageAliases = {
    1: 'starter',
    2: 'modifier',
    3: 'brightened',
    4: 'compounds',
    5: 'y_vowels_1',
    6: 'y_vowels_2',
    7: 'w_compounds_1',
    8: 'w_compounds_2',
    9: 'special',
  };

  Future<List<String>> loadCoreVowels() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadCoreVowelsFromString(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<List<String>> loadVowelsByStemOrientation(
    String orientation, {
    List<String>? excludeVowelTypes,
  }) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelsByStemOrientationFromString(
        yamlText,
        orientation,
        excludeVowelTypes: excludeVowelTypes,
      );
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<List<String>> loadVowelsByTeachingStageAndOrientation(
    int teachingStage,
    String orientation,
  ) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelsByTeachingStagesAndOrientationFromString(
        yamlText,
        [teachingStage],
        orientation,
      );
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<List<String>> loadVowelsByTeachingStagesAndOrientation(
    List<int> teachingStages,
    String orientation,
  ) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelsByTeachingStagesAndOrientationFromString(
        yamlText,
        teachingStages,
        orientation,
      );
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<Map<String, String>> loadVowelPronunciations(String accent) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelPronunciationsFromString(yamlText, accent);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<Map<String, String>> loadVowelRomanizationMap() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelRomanizationMapFromString(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  List<String> loadCoreVowelsFromString(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final List<String> coreVowels = [];
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      if (vowel['vowel_type'] == 'core') {
        coreVowels.add(vowel['glyph'] as String);
      }
    }

    if (coreVowels.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No core vowels found.',
      );
    }

    return coreVowels;
  }

  List<String> loadVowelsByStemOrientationFromString(
    String yamlText,
    String orientation, {
    List<String>? excludeVowelTypes,
  }) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final List<String> filtered = [];
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      if (vowel['stem_orientation'] == orientation) {
        if (excludeVowelTypes != null &&
            excludeVowelTypes.contains(vowel['vowel_type'])) {
          continue;
        }
        filtered.add(vowel['glyph'] as String);
      }
    }

    if (filtered.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No vowels found for stem orientation $orientation.',
      );
    }

    return filtered;
  }

  List<String> loadVowelsByTeachingStageAndOrientationFromString(
    String yamlText,
    int teachingStage,
    String orientation,
  ) {
    return loadVowelsByTeachingStagesAndOrientationFromString(
      yamlText,
      [teachingStage],
      orientation,
    );
  }

  List<String> loadVowelsByTeachingStagesAndOrientationFromString(
    String yamlText,
    List<int> teachingStages,
    String orientation,
  ) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final Set<int> stages = teachingStages.toSet();
    final List<String> filtered = [];
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      if (_teachingStageMatchesAny(vowel['teaching_stage'], stages) &&
          _stemOrientationMatches(vowel['stem_orientation'], orientation)) {
        filtered.add(vowel['glyph'] as String);
      }
    }

    if (filtered.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No ${stages.join(', ')} vowels found for stem orientation $orientation.',
      );
    }

    return filtered;
  }

  Map<String, String> loadVowelPronunciationsFromString(
    String yamlText,
    String accent,
  ) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final Map<String, String> pronunciations = {};
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      final String glyph = vowel['glyph'] as String;
      final YamlMap? rrSets = vowel['rr_sets'] as YamlMap?;
      final YamlMap? selected = rrSets?[accent] as YamlMap?;
      final YamlMap? british = rrSets?['british'] as YamlMap?;
      final YamlMap? rr = vowel['rr'] as YamlMap?;
      final String? recommended = (selected?['recommended'] as String?) ??
          (british?['recommended'] as String?) ??
          (rr?['recommended'] as String?);
      final String? targetSound = (selected?['target_sound'] as String?) ??
          (british?['target_sound'] as String?) ??
          (rr?['target_sound'] as String?);
      final String? hint = recommended ?? targetSound;
      if (hint != null && hint.isNotEmpty) {
        pronunciations[glyph] = hint;
      }
    }

    if (pronunciations.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No vowel pronunciations found.',
      );
    }

    return pronunciations;
  }

  Map<String, String> loadVowelRomanizationMapFromString(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final Map<String, String> romanizationByGlyph = {};
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      final String glyph = vowel['glyph'] as String;
      final String? romanization = vowel['romanization'] as String?;
      if (romanization != null && romanization.isNotEmpty) {
        romanizationByGlyph[glyph] = romanization;
      }
    }

    if (romanizationByGlyph.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No vowel romanization values found.',
      );
    }

    return romanizationByGlyph;
  }

  bool _teachingStageMatches(Object? rawStage, int teachingStage) {
    if (rawStage == null) {
      return false;
    }
    if (rawStage is int) {
      return rawStage == teachingStage;
    }
    if (rawStage is num) {
      return rawStage.toInt() == teachingStage;
    }
    if (rawStage is String) {
      final int? parsed = int.tryParse(rawStage);
      if (parsed != null) {
        return parsed == teachingStage;
      }
      final String? alias = _stageAliases[teachingStage];
      if (alias == null) {
        return false;
      }
      return rawStage == alias;
    }
    return false;
  }

  bool _stemOrientationMatches(Object? rawOrientation, String orientation) {
    if (rawOrientation == null) {
      return false;
    }
    final String? raw = rawOrientation is String ? rawOrientation : null;
    if (raw == null) {
      return false;
    }
    if (raw == orientation) {
      return true;
    }
    if (orientation == 'vertical') {
      return raw == 'down';
    }
    if (orientation == 'horizontal') {
      return raw == 'up';
    }
    return false;
  }

  bool _teachingStageMatchesAny(Object? rawStage, Set<int> stages) {
    for (final stage in stages) {
      if (_teachingStageMatches(rawStage, stage)) {
        return true;
      }
    }
    return false;
  }
}
