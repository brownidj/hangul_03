import 'package:flutter/services.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/final_yaml_loader.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:yaml/yaml.dart';

class Stage9AudioCombination {
  const Stage9AudioCombination({
    required this.consonant,
    required this.vowel,
    required this.finalConsonant,
    required this.glyph,
  });

  final String consonant;
  final String vowel;
  final String finalConsonant;
  final String glyph;
}

Future<List<Stage9AudioCombination>> loadStage9AudioCombinations() async {
  const ConsonantYamlLoader consonantLoader = ConsonantYamlLoader();
  const VowelYamlLoader vowelLoader = VowelYamlLoader();
  const FinalYamlLoader finalLoader = FinalYamlLoader();
  const SyllableYamlLoader syllableLoader = SyllableYamlLoader();

  final List<String> consonants = await consonantLoader
      .loadConsonantsForTeachingStages(const ['base', 'aspirated']);
  final List<String> verticalVowels =
      await vowelLoader.loadVowelsByTeachingStagesAndOrientation(
    const [1, 2, 3, 5, 6, 7, 8],
    'vertical',
  );
  final List<String> horizontalVowels =
      await vowelLoader.loadVowelsByTeachingStagesAndOrientation(
    const [1, 2, 3, 5, 6, 7, 8],
    'horizontal',
  );
  final List<String> finals = await finalLoader.loadBatchimBasicsFinals();
  final catalog = await syllableLoader.loadCatalog();

  final List<String> vowels = [...verticalVowels, ...horizontalVowels];
  final List<Stage9AudioCombination> combinations = [];
  for (final consonant in consonants) {
    for (final vowel in vowels) {
      for (final finalConsonant in finals) {
        if (!catalog.hasCombination(
          consonant: consonant,
          vowel: vowel,
          finalConsonant: finalConsonant,
          allowCvFallback: false,
        )) {
          continue;
        }
        final String? glyph = catalog.glyphFor(
          consonant: consonant,
          vowel: vowel,
          finalConsonant: finalConsonant,
          allowCvFallback: false,
        );
        if (glyph == null || glyph.isEmpty) {
          continue;
        }
        combinations.add(
          Stage9AudioCombination(
            consonant: consonant,
            vowel: vowel,
            finalConsonant: finalConsonant,
            glyph: glyph,
          ),
        );
      }
    }
  }
  return combinations;
}

Future<Map<String, String>> loadAudioIndexMap() async {
  final String yamlText =
      await rootBundle.loadString('assets/data/audio_index.yaml');
  final YamlMap doc = loadYaml(yamlText) as YamlMap;
  final YamlMap? index = doc['audio_index'] as YamlMap?;
  if (index == null) {
    return const {};
  }
  final Map<String, String> parsed = {};
  for (final entry in index.entries) {
    final String? key = entry.key is String ? entry.key as String : null;
    final String? value = entry.value is String ? entry.value as String : null;
    if (key == null || key.isEmpty || value == null || value.isEmpty) {
      continue;
    }
    parsed[key] = value;
  }
  return parsed;
}
