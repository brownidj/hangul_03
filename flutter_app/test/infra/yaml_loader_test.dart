import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/final_yaml_loader.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';

const String _vowelsYaml = '''
vowels:
  - glyph: "ㅏ"
    stem_orientation: vertical
    teaching_stage: 1
    rr_sets:
      british:
        recommended: "as in 'cat'"
  - glyph: "ㅐ"
    stem_orientation: vertical
    teaching_stage: brightened
    rr_sets:
      british:
        recommended: "as in 'bed'"
  - glyph: "ㅣ"
    stem_orientation: horizontal
    teaching_stage: 2
    rr_sets:
      british:
        target_sound: "ee; close front vowel"
  - glyph: "ㅗ"
    stem_orientation: horizontal
    teaching_stage: 1
    rr_sets:
      british:
        recommended: "as in 'goat'"
  - glyph: "ㅑ"
    stem_orientation: vertical
    teaching_stage: y_vowels_1
    rr_sets:
      british:
        recommended: "as in 'yank'"
  - glyph: "ㅒ"
    stem_orientation: vertical
    teaching_stage: y_vowels_2
    rr_sets:
      british:
        recommended: "as in 'yes'"
  - glyph: "ㅘ"
    stem_orientation: vertical
    teaching_stage: w_compounds_1
    rr_sets:
      british:
        recommended: "as in 'water'"
  - glyph: "ㅙ"
    stem_orientation: vertical
    teaching_stage: w_compounds_2
    rr_sets:
      british:
        recommended: "as in 'wet'"
''';

const String _consonantsYaml = '''
consonants:
  - glyph: "ㄱ"
    teaching_stage: base
    rr_sets:
      british:
        recommended: "as in the k of 'ski' (no puff of air)"
  - glyph: "ㄴ"
    teaching_stage: base
  - glyph: "ㅋ"
    teaching_stage: aspirated
    rr_sets:
      british:
        target_sound: "aspirated velar stop; strong puff of air"
''';

const String _syllablesYaml = '''
syllables:
  - glyph: "가"
    consonant: "ㄱ"
    vowel: "ㅏ"
    tag: allowed
  - glyph: "나"
    consonant: "ㄴ"
    vowel: "ㅏ"
    tag: special
  - glyph: "각"
    consonant: "ㄱ"
    vowel: "ㅏ"
    final_consonant: "ㄱ"
    tag: allowed
    음역_eum-yeok:
      british: "gak"
''';

const String _finalsYaml = '''
finals:
  - glyph: "ㄱ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㄱ"
  - glyph: "ㄴ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㄴ"
  - glyph: "ㄷ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㄷ"
  - glyph: "ㄹ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㄹ"
  - glyph: "ㅁ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㅁ"
  - glyph: "ㅂ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㅂ"
  - glyph: "ㅇ"
    teaching_stage: batchim_basics
    final_sound_bucket: "ㅇ"
neutralization:
  "ㄷ": ["ㄷ", "ㅌ", "ㅅ", "ㅆ", "ㅈ", "ㅊ", "ㅎ"]
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('VowelYamlLoader returns only stage 1 vertical vowels', () async {
    const loader = VowelYamlLoader();
    final vowels = loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      1,
      'vertical',
    );
    expect(vowels, ['ㅏ']);
  });

  test('VowelYamlLoader returns pronunciation hints', () async {
    const loader = VowelYamlLoader();
    final hints =
        loader.loadVowelPronunciationsFromString(_vowelsYaml, 'british');
    expect(hints['ㅏ'], "as in 'cat'");
    expect(hints['ㅣ'], 'ee; close front vowel');
  });

  test('VowelYamlLoader maps up/down orientation to panels', () async {
    const loader = VowelYamlLoader();
    final vertical = loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      1,
      'vertical',
    );
    final horizontal = loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      1,
      'horizontal',
    );
    expect(vertical, ['ㅏ']);
    expect(horizontal, ['ㅗ']);
  });

  test('VowelYamlLoader maps stage 3 to brightened vowels', () async {
    const loader = VowelYamlLoader();
    final brightened = loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      3,
      'vertical',
    );
    expect(brightened, ['ㅐ']);
  });

  test('VowelYamlLoader maps stages 5 and 6 to split y-vowels', () async {
    const loader = VowelYamlLoader();
    final yVowels1 = loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      5,
      'vertical',
    );
    final yVowels2 = loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      6,
      'vertical',
    );
    expect(yVowels1, ['ㅑ']);
    expect(yVowels2, ['ㅒ']);
  });

  test('VowelYamlLoader maps stages 7 and 8 to split w-compounds', () async {
    const loader = VowelYamlLoader();
    final wCompounds1 =
        loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      7,
      'vertical',
    );
    final wCompounds2 =
        loader.loadVowelsByTeachingStageAndOrientationFromString(
      _vowelsYaml,
      8,
      'vertical',
    );
    expect(wCompounds1, ['ㅘ']);
    expect(wCompounds2, ['ㅙ']);
  });

  test('ConsonantYamlLoader returns only base consonants', () async {
    const loader = ConsonantYamlLoader();
    final consonants =
        await loader.loadBaseConsonantsFromString(_consonantsYaml);
    expect(consonants, ['ㄱ', 'ㄴ']);
  });

  test('ConsonantYamlLoader filters by teaching stages', () async {
    const loader = ConsonantYamlLoader();
    final consonants = loader.loadConsonantsForTeachingStagesFromString(
      _consonantsYaml,
      const ['base', 'aspirated'],
    );
    expect(consonants, ['ㄱ', 'ㄴ', 'ㅋ']);
  });

  test('ConsonantYamlLoader returns pronunciation hints', () async {
    const loader = ConsonantYamlLoader();
    final hints = loader.loadConsonantPronunciationsFromString(
        _consonantsYaml, 'british');
    expect(hints['ㄱ'], "as in the k of 'ski' (no puff of air)");
    expect(hints['ㅋ'], 'aspirated velar stop; strong puff of air');
  });

  test('SyllableYamlLoader builds consonant-vowel map', () async {
    const loader = SyllableYamlLoader();
    final catalog = loader.loadCatalogFromString(_syllablesYaml);
    expect(catalog.glyphFor(consonant: 'ㄱ', vowel: 'ㅏ'), '가');
    expect(catalog.glyphFor(consonant: 'ㄴ', vowel: 'ㅏ'), isNull);
    expect(catalog.glyphFor(consonant: 'ㄷ', vowel: 'ㅏ'), isNull);
  });

  test('SyllableYamlLoader can include special-tag rows on demand', () async {
    const loader = SyllableYamlLoader();
    final catalog = loader.loadCatalogFromString(
      _syllablesYaml,
      includeTags: {'allowed', 'special'},
    );
    expect(catalog.glyphFor(consonant: 'ㄱ', vowel: 'ㅏ'), '가');
    expect(catalog.glyphFor(consonant: 'ㄴ', vowel: 'ㅏ'), '나');
  });

  test('SyllableYamlLoader supports final_consonant keys', () async {
    const loader = SyllableYamlLoader();
    final catalog = loader.loadCatalogFromString(_syllablesYaml);
    expect(
      catalog.glyphFor(consonant: 'ㄱ', vowel: 'ㅏ', finalConsonant: 'ㄱ'),
      '각',
    );
  });

  test('SyllableYamlLoader transliterations include final_consonant keys', () {
    const loader = SyllableYamlLoader();
    final transliterations = loader.loadSyllableTransliterationsFromString(
      _syllablesYaml,
      'british',
      includeTags: {'allowed'},
    );
    expect(transliterations['ㄱ|ㅏ|ㄱ'], 'gak');
  });

  test('FinalYamlLoader returns the Stage 9 batchim basics set', () async {
    const loader = FinalYamlLoader();
    final finals = loader.loadBatchimBasicsFinalsFromString(_finalsYaml);
    expect(finals, ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅇ']);
  });

  test('FinalYamlLoader expands ㄷ neutralization spellings', () async {
    const loader = FinalYamlLoader();
    final mapping =
        loader.loadFinalSoundBucketsByWrittenFinalFromString(_finalsYaml);
    expect(mapping['ㄷ'], 'ㄷ');
    expect(mapping['ㅌ'], 'ㄷ');
    expect(mapping['ㅅ'], 'ㄷ');
    expect(mapping['ㅆ'], 'ㄷ');
    expect(mapping['ㅈ'], 'ㄷ');
    expect(mapping['ㅊ'], 'ㄷ');
    expect(mapping['ㅎ'], 'ㄷ');
  });
}
