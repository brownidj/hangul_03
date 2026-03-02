import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';
import 'yaml_loader_error_mapper.dart';

class ConsonantYamlLoader {
  const ConsonantYamlLoader();

  Future<List<String>> loadBaseConsonants() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/consonants.yaml');
      return loadBaseConsonantsFromString(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<Map<String, String>> loadConsonantPronunciations(
    String accent,
  ) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/consonants.yaml');
      return loadConsonantPronunciationsFromString(yamlText, accent);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  List<String> loadBaseConsonantsFromString(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList consonants = doc['consonants'] as YamlList;

    final List<String> baseConsonants = [];
    for (final entry in consonants) {
      final YamlMap consonant = entry as YamlMap;
      if (consonant['teaching_stage'] == 'base') {
        baseConsonants.add(consonant['glyph'] as String);
      }
    }

    if (baseConsonants.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No base consonants found.',
      );
    }

    return baseConsonants;
  }

  Map<String, String> loadConsonantPronunciationsFromString(
    String yamlText,
    String accent,
  ) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList consonants = doc['consonants'] as YamlList;

    final Map<String, String> pronunciations = {};
    for (final entry in consonants) {
      final YamlMap consonant = entry as YamlMap;
      final String glyph = consonant['glyph'] as String;
      final YamlMap? rrSets = consonant['rr_sets'] as YamlMap?;
      final YamlMap? selected = rrSets?[accent] as YamlMap?;
      final YamlMap? british = rrSets?['british'] as YamlMap?;
      final YamlMap? rr = consonant['rr'] as YamlMap?;
      final String? recommended =
          (selected?['recommended'] as String?) ??
              (british?['recommended'] as String?) ??
              (rr?['recommended'] as String?);
      final String? targetSound =
          (selected?['target_sound'] as String?) ??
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
        'No consonant pronunciations found.',
      );
    }

    return pronunciations;
  }
}
