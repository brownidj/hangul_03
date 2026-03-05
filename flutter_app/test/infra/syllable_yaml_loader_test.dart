import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:yaml/yaml.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stage 1 syllables include rr_spellingish for each accent', () async {
    final String vowelsYaml = File('assets/data/vowels.yaml').readAsStringSync();
    final String consonantsYaml =
        File('assets/data/consonants.yaml').readAsStringSync();
    final String syllablesYaml =
        File('assets/data/syllables.yaml').readAsStringSync();

    const vowelLoader = VowelYamlLoader();
    final Set<String> stage1Vowels = {
      ...vowelLoader.loadVowelsByTeachingStageAndOrientationFromString(
        vowelsYaml,
        1,
        'vertical',
      ),
      ...vowelLoader.loadVowelsByTeachingStageAndOrientationFromString(
        vowelsYaml,
        1,
        'horizontal',
      ),
    };

    const consonantLoader = ConsonantYamlLoader();
    final Set<String> baseConsonants =
        (await consonantLoader.loadBaseConsonantsFromString(consonantsYaml))
            .toSet();

    final YamlMap doc = loadYaml(syllablesYaml) as YamlMap;
    final YamlList syllables = doc['syllables'] as YamlList;

    final List<YamlMap> stage1Entries = [];
    for (final entry in syllables) {
      final YamlMap syllable = entry as YamlMap;
      final String consonant = syllable['consonant'] as String;
      final String vowel = syllable['vowel'] as String;
      if (baseConsonants.contains(consonant) && stage1Vowels.contains(vowel)) {
        stage1Entries.add(syllable);
      }
    }

    expect(stage1Entries, isNotEmpty);

    for (final YamlMap syllable in stage1Entries) {
      final String glyph = syllable['glyph'] as String;
      final YamlMap? spellingish = syllable['rr_spellingish'] as YamlMap?;
      expect(
        spellingish,
        isNotNull,
        reason: 'Missing rr_spellingish for $glyph',
      );
      for (final String accent in ['british', 'american', 'australian']) {
        final String? value = spellingish?[accent] as String?;
        expect(
          value,
          isNotNull,
          reason: 'Missing rr_spellingish.$accent for $glyph',
        );
        expect(
          value!.trim(),
          isNotEmpty,
          reason: 'Empty rr_spellingish.$accent for $glyph',
        );
      }
    }

    final Map<String, YamlMap> byGlyph = {
      for (final entry in syllables)
        (entry as YamlMap)['glyph'] as String: entry,
    };
    for (final String glyph in ['가', '너', '우']) {
      final YamlMap? syllable = byGlyph[glyph];
      expect(syllable, isNotNull, reason: 'Missing syllable $glyph');
      expect(
        syllable?['rr_spellingish'],
        isNotNull,
        reason: 'Missing rr_spellingish for $glyph',
      );
    }
  });
}
