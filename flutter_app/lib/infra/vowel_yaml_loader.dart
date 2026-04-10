import 'package:flutter/services.dart';

import 'vowel_yaml_parsers.dart';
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
    return _loadList((yamlText) => loadCoreVowelsFromString(yamlText));
  }

  Future<List<String>> loadVowelsByStemOrientation(
    String orientation, {
    List<String>? excludeVowelTypes,
  }) async {
    return _loadList(
      (yamlText) => loadVowelsByStemOrientationFromString(
        yamlText,
        orientation,
        excludeVowelTypes: excludeVowelTypes,
      ),
    );
  }

  Future<List<String>> loadVowelsByTeachingStageAndOrientation(
    int teachingStage,
    String orientation,
  ) async {
    return _loadList(
      (yamlText) => loadVowelsByTeachingStagesAndOrientationFromString(
        yamlText,
        <int>[teachingStage],
        orientation,
      ),
    );
  }

  Future<List<String>> loadVowelsByTeachingStagesAndOrientation(
    List<int> teachingStages,
    String orientation,
  ) async {
    return _loadList(
      (yamlText) => loadVowelsByTeachingStagesAndOrientationFromString(
        yamlText,
        teachingStages,
        orientation,
      ),
    );
  }

  Future<Map<String, String>> loadVowelPronunciations(String accent) async {
    return _loadMap(
      (yamlText) => loadVowelPronunciationsFromString(yamlText, accent),
    );
  }

  Future<Map<String, String>> loadVowelRomanizationMap() async {
    return _loadMap(loadVowelRomanizationMapFromString);
  }

  List<String> loadCoreVowelsFromString(String yamlText) {
    final vowels = VowelYamlParsers.parseVowels(yamlText);
    return VowelYamlParsers.loadCoreVowels(vowels);
  }

  List<String> loadVowelsByStemOrientationFromString(
    String yamlText,
    String orientation, {
    List<String>? excludeVowelTypes,
  }) {
    final vowels = VowelYamlParsers.parseVowels(yamlText);
    return VowelYamlParsers.loadByStemOrientation(
      vowels,
      orientation,
      excludeVowelTypes: excludeVowelTypes,
    );
  }

  List<String> loadVowelsByTeachingStageAndOrientationFromString(
    String yamlText,
    int teachingStage,
    String orientation,
  ) {
    return loadVowelsByTeachingStagesAndOrientationFromString(
      yamlText,
      <int>[teachingStage],
      orientation,
    );
  }

  List<String> loadVowelsByTeachingStagesAndOrientationFromString(
    String yamlText,
    List<int> teachingStages,
    String orientation,
  ) {
    final vowels = VowelYamlParsers.parseVowels(yamlText);
    return VowelYamlParsers.loadByTeachingStagesAndOrientation(
      vowels,
      teachingStages.toSet(),
      orientation,
      _stageAliases,
    );
  }

  Map<String, String> loadVowelPronunciationsFromString(
    String yamlText,
    String accent,
  ) {
    final vowels = VowelYamlParsers.parseVowels(yamlText);
    return VowelYamlParsers.loadPronunciations(vowels, accent);
  }

  Map<String, String> loadVowelRomanizationMapFromString(String yamlText) {
    final vowels = VowelYamlParsers.parseVowels(yamlText);
    return VowelYamlParsers.loadRomanizationMap(vowels);
  }

  Future<List<String>> _loadList(
    List<String> Function(String yamlText) transform,
  ) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return transform(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<Map<String, String>> _loadMap(
    Map<String, String> Function(String yamlText) transform,
  ) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/vowels.yaml');
      return transform(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }
}
