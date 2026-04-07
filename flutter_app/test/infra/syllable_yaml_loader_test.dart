import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:yaml/yaml.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stage 1 syllables include 음역_eum-yeok for each accent', () async {
    final String vowelsYaml =
        File('assets/data/vowels.yaml').readAsStringSync();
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
      final YamlMap? spellingish = syllable['음역_eum-yeok'] as YamlMap?;
      expect(
        spellingish,
        isNotNull,
        reason: 'Missing 음역_eum-yeok for $glyph',
      );
      for (final String accent in ['british', 'american', 'australian']) {
        final String? value = spellingish?[accent] as String?;
        expect(
          value,
          isNotNull,
          reason: 'Missing 음역_eum-yeok.$accent for $glyph',
        );
        expect(
          value!.trim(),
          isNotEmpty,
          reason: 'Empty 음역_eum-yeok.$accent for $glyph',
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
        syllable?['음역_eum-yeok'],
        isNotNull,
        reason: 'Missing 음역_eum-yeok for $glyph',
      );
    }
  });

  test(
      'Highest configured stage syllables have viable TTS glyphs and 음역_eum-yeok accents',
      () {
    final String vowelsYaml =
        File('assets/data/vowels.yaml').readAsStringSync();
    final String consonantsYaml =
        File('assets/data/consonants.yaml').readAsStringSync();
    final String syllablesYaml =
        File('assets/data/syllables.yaml').readAsStringSync();

    const Set<String> highestStageVowelTags = {
      '1',
      '2',
      'brightened',
      'y_vowels_1',
      'y_vowels_2',
      'w_compounds_1',
      'w_compounds_2',
    };
    const Set<String> highestStageConsonantTags = {'base', 'aspirated'};

    final YamlMap vowelsDoc = loadYaml(vowelsYaml) as YamlMap;
    final YamlList vowels = vowelsDoc['vowels'] as YamlList;
    final Set<String> highestStageVowels = {
      for (final entry in vowels)
        if (entry is YamlMap &&
            highestStageVowelTags
                .contains((entry['teaching_stage'] ?? '').toString()))
          (entry['glyph'] ?? '').toString(),
    }..remove('');

    final YamlMap consonantsDoc = loadYaml(consonantsYaml) as YamlMap;
    final YamlList consonants = consonantsDoc['consonants'] as YamlList;
    final Set<String> highestStageConsonants = {
      for (final entry in consonants)
        if (entry is YamlMap &&
            highestStageConsonantTags
                .contains((entry['teaching_stage'] ?? '').toString()))
          (entry['glyph'] ?? '').toString(),
    }..remove('');

    final YamlMap syllableDoc = loadYaml(syllablesYaml) as YamlMap;
    final YamlList syllables = syllableDoc['syllables'] as YamlList;
    final List<YamlMap> highestStageEntries = [];
    for (final entry in syllables) {
      final YamlMap syllable = entry as YamlMap;
      final String consonant = (syllable['consonant'] ?? '').toString();
      final String vowel = (syllable['vowel'] ?? '').toString();
      final String tag = (syllable['tag'] ?? 'allowed').toString();
      if (highestStageConsonants.contains(consonant) &&
          highestStageVowels.contains(vowel) &&
          tag == 'allowed') {
        highestStageEntries.add(syllable);
      }
    }

    expect(highestStageEntries, isNotEmpty);
    final RegExp hangulSyllable = RegExp(r'^[\uAC00-\uD7A3]$');
    for (final YamlMap syllable in highestStageEntries) {
      final String glyph = (syllable['glyph'] ?? '').toString();
      expect(glyph, isNotEmpty, reason: 'Missing glyph for $syllable');
      expect(
        hangulSyllable.hasMatch(glyph),
        isTrue,
        reason: 'Non-Hangul/invalid TTS glyph for $glyph',
      );

      final YamlMap? spellingish = syllable['음역_eum-yeok'] as YamlMap?;
      expect(spellingish, isNotNull, reason: 'Missing 음역_eum-yeok for $glyph');
      for (final String accent in ['british', 'american', 'australian']) {
        final String? value = spellingish?[accent] as String?;
        expect(value, isNotNull,
            reason: 'Missing 음역_eum-yeok.$accent for $glyph');
        expect(
          value!.trim(),
          isNotEmpty,
          reason: 'Empty 음역_eum-yeok.$accent for $glyph',
        );
      }
    }
  });

  test('Syllable matrix is complete for all consonant-vowel combinations', () {
    final String vowelsYaml =
        File('assets/data/vowels.yaml').readAsStringSync();
    final String consonantsYaml =
        File('assets/data/consonants.yaml').readAsStringSync();
    final String syllablesYaml =
        File('assets/data/syllables.yaml').readAsStringSync();

    final YamlMap vowelsDoc = loadYaml(vowelsYaml) as YamlMap;
    final YamlList vowels = vowelsDoc['vowels'] as YamlList;
    final Set<String> allVowels = {
      for (final entry in vowels)
        if (entry is YamlMap) (entry['glyph'] ?? '').toString(),
    }..remove('');

    final YamlMap consonantsDoc = loadYaml(consonantsYaml) as YamlMap;
    final YamlList consonants = consonantsDoc['consonants'] as YamlList;
    final Set<String> allConsonants = {
      for (final entry in consonants)
        if (entry is YamlMap) (entry['glyph'] ?? '').toString(),
    }..remove('');

    final YamlMap syllableDoc = loadYaml(syllablesYaml) as YamlMap;
    final YamlList syllables = syllableDoc['syllables'] as YamlList;
    final Set<String> keys = {
      for (final entry in syllables)
        if (entry is YamlMap)
          '${(entry['consonant'] ?? '').toString()}|${(entry['vowel'] ?? '').toString()}',
    };

    final List<String> missing = [];
    for (final consonant in allConsonants) {
      for (final vowel in allVowels) {
        final key = '$consonant|$vowel';
        if (!keys.contains(key)) {
          missing.add(key);
        }
      }
    }
    expect(
      missing,
      isEmpty,
      reason: 'Missing syllable rows for: ${missing.join(', ')}',
    );
  });

  test('Batchim focused CVC sets cover 7 finals for 가 and 바', () {
    final String syllablesYaml =
        File('assets/data/syllables.yaml').readAsStringSync();
    final YamlMap syllableDoc = loadYaml(syllablesYaml) as YamlMap;
    final YamlList syllables = syllableDoc['syllables'] as YamlList;

    final Set<String> targets = {
      for (final entry in syllables)
        if (entry is YamlMap)
          '${(entry['consonant'] ?? '').toString()}|'
              '${(entry['vowel'] ?? '').toString()}|'
              '${(entry['final_consonant'] ?? '').toString()}',
    };

    for (final base in ['ㄱ|ㅏ', 'ㅂ|ㅏ']) {
      for (final finalConsonant in ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅇ']) {
        expect(
          targets.contains('$base|$finalConsonant'),
          isTrue,
          reason: 'Missing focused CVC row for $base + $finalConsonant',
        );
      }
    }
  });
}
