import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';
import '../domain/syllable_catalog.dart';
import 'yaml_loader_error_mapper.dart';

class SyllableYamlLoader {
  const SyllableYamlLoader();

  Future<SyllableCatalog> loadCatalog() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/syllables.yaml');
      return loadCatalogFromString(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  SyllableCatalog loadCatalogFromString(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList syllables = doc['syllables'] as YamlList;

    final Map<String, String> map = {};
    for (final entry in syllables) {
      final YamlMap syllable = entry as YamlMap;
      final String consonant = syllable['consonant'] as String;
      final String vowel = syllable['vowel'] as String;
      final String glyph = syllable['glyph'] as String;
      map[SyllableCatalog.keyOf(consonant, vowel)] = glyph;
    }

    if (map.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No syllables found.',
      );
    }

    return SyllableCatalog(map);
  }
}
