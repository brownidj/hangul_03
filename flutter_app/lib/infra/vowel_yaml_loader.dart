import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';
import 'yaml_loader_error_mapper.dart';

class VowelYamlLoader {
  const VowelYamlLoader();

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
    String teachingStage,
    String orientation,
  ) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelsByTeachingStageAndOrientationFromString(
        yamlText,
        teachingStage,
        orientation,
      );
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<Map<String, String>> loadVowelPronunciations() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return loadVowelPronunciationsFromString(yamlText);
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
    String teachingStage,
    String orientation,
  ) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final List<String> filtered = [];
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      if (vowel['teaching_stage'] == teachingStage &&
          vowel['stem_orientation'] == orientation) {
        filtered.add(vowel['glyph'] as String);
      }
    }

    if (filtered.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No $teachingStage vowels found for stem orientation $orientation.',
      );
    }

    return filtered;
  }

  Map<String, String> loadVowelPronunciationsFromString(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList vowels = doc['vowels'] as YamlList;

    final Map<String, String> pronunciations = {};
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      final String glyph = vowel['glyph'] as String;
      final YamlMap? rr = vowel['rr'] as YamlMap?;
      final String? recommended = rr?['recommended'] as String?;
      final String? targetSound = rr?['target_sound'] as String?;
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
}
