import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';
import '../domain/syllable_catalog.dart';
import 'yaml_loader_error_mapper.dart';

class SyllableYamlLoader {
  const SyllableYamlLoader();

  static const Set<String> defaultIncludedTags = {'allowed'};

  Future<SyllableCatalog> loadCatalog() async {
    return loadCatalogWithTags(defaultIncludedTags);
  }

  Future<SyllableCatalog> loadCatalogWithTags(Set<String> includeTags) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/syllables.yaml');
      return loadCatalogFromString(yamlText, includeTags: includeTags);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  SyllableCatalog loadCatalogFromString(
    String yamlText, {
    Set<String> includeTags = defaultIncludedTags,
  }) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList syllables = doc['syllables'] as YamlList;

    final Map<String, String> map = {};
    for (final entry in syllables) {
      final YamlMap syllable = entry as YamlMap;
      final String tag = _resolveTag(syllable);
      if (!includeTags.contains(tag)) {
        continue;
      }
      final String consonant = syllable['consonant'] as String;
      final String vowel = syllable['vowel'] as String;
      final String finalConsonant =
          (syllable['final_consonant'] as String? ?? '').trim();
      final String glyph = syllable['glyph'] as String;
      map[SyllableCatalog.keyOf(
        consonant,
        vowel,
        finalConsonant: finalConsonant.isEmpty ? null : finalConsonant,
      )] = glyph;
    }

    if (map.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No syllables found.',
      );
    }

    return SyllableCatalog(map);
  }

  Future<Map<String, String>> loadSyllableTransliterations(
    String accent,
  ) async {
    return loadSyllableTransliterationsWithTags(
      accent,
      includeTags: defaultIncludedTags,
    );
  }

  Future<Map<String, String>> loadSyllableTransliterationsWithTags(
    String accent, {
    Set<String> includeTags = defaultIncludedTags,
  }) async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/syllables.yaml');
      return loadSyllableTransliterationsFromString(
        yamlText,
        accent,
        includeTags: includeTags,
      );
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Map<String, String> loadSyllableTransliterationsFromString(
    String yamlText,
    String accent, {
    Set<String> includeTags = defaultIncludedTags,
  }) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList syllables = doc['syllables'] as YamlList;

    final Map<String, String> transliterations = {};
    for (final entry in syllables) {
      final YamlMap syllable = entry as YamlMap;
      final String tag = _resolveTag(syllable);
      if (!includeTags.contains(tag)) {
        continue;
      }
      final String consonant = syllable['consonant'] as String;
      final String vowel = syllable['vowel'] as String;
      final String finalConsonant =
          (syllable['final_consonant'] as String? ?? '').trim();
      final YamlMap? raw = syllable['음역_eum-yeok'] as YamlMap?;
      if (raw == null) {
        continue;
      }
      final String? selected = raw[accent] as String?;
      final String? british = raw['british'] as String?;
      String? hint = selected ?? british;
      if (hint == null || hint.isEmpty) {
        for (final value in raw.values) {
          if (value is String && value.isNotEmpty) {
            hint = value;
            break;
          }
        }
      }
      if (hint != null && hint.isNotEmpty) {
        transliterations[SyllableCatalog.keyOf(
          consonant,
          vowel,
          finalConsonant: finalConsonant.isEmpty ? null : finalConsonant,
        )] = hint;
      }
    }

    return transliterations;
  }

  String _resolveTag(YamlMap syllable) {
    final Object? raw = syllable['tag'];
    final String tag = raw == null ? '' : raw.toString().trim();
    return tag.isEmpty ? 'allowed' : tag;
  }
}
