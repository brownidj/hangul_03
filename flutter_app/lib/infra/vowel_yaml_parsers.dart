import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';

class VowelYamlParsers {
  const VowelYamlParsers._();

  static YamlList parseVowels(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    return doc['vowels'] as YamlList;
  }

  static List<String> loadCoreVowels(YamlList vowels) {
    final List<String> coreVowels = <String>[];
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      if (vowel['vowel_type'] == 'core') {
        coreVowels.add(vowel['glyph'] as String);
      }
    }

    if (coreVowels.isEmpty) {
      throw HangulError(HangulErrorCode.emptyDataset, 'No core vowels found.');
    }
    return coreVowels;
  }

  static List<String> loadByStemOrientation(
    YamlList vowels,
    String orientation, {
    List<String>? excludeVowelTypes,
  }) {
    final List<String> filtered = <String>[];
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

  static List<String> loadByTeachingStagesAndOrientation(
    YamlList vowels,
    Set<int> stages,
    String orientation,
    Map<int, String> stageAliases,
  ) {
    final List<String> filtered = <String>[];
    for (final entry in vowels) {
      final YamlMap vowel = entry as YamlMap;
      if (teachingStageMatchesAny(
              vowel['teaching_stage'], stages, stageAliases) &&
          stemOrientationMatches(vowel['stem_orientation'], orientation)) {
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

  static Map<String, String> loadPronunciations(
      YamlList vowels, String accent) {
    final Map<String, String> pronunciations = <String, String>{};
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

  static Map<String, String> loadRomanizationMap(YamlList vowels) {
    final Map<String, String> romanizationByGlyph = <String, String>{};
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

  static bool teachingStageMatchesAny(
    Object? rawStage,
    Set<int> stages,
    Map<int, String> stageAliases,
  ) {
    for (final int stage in stages) {
      if (teachingStageMatches(rawStage, stage, stageAliases)) {
        return true;
      }
    }
    return false;
  }

  static bool teachingStageMatches(
    Object? rawStage,
    int teachingStage,
    Map<int, String> stageAliases,
  ) {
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
      final String? alias = stageAliases[teachingStage];
      return alias != null && rawStage == alias;
    }
    return false;
  }

  static bool stemOrientationMatches(
      Object? rawOrientation, String orientation) {
    if (rawOrientation is! String) {
      return false;
    }
    if (rawOrientation == orientation) {
      return true;
    }
    if (orientation == 'vertical') {
      return rawOrientation == 'down';
    }
    if (orientation == 'horizontal') {
      return rawOrientation == 'up';
    }
    return false;
  }
}
