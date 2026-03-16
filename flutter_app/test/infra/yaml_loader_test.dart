import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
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
  - glyph: "나"
    consonant: "ㄴ"
    vowel: "ㅏ"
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
    expect(catalog.glyphFor(consonant: 'ㄴ', vowel: 'ㅏ'), '나');
    expect(catalog.glyphFor(consonant: 'ㄷ', vowel: 'ㅏ'), isNull);
  });
}
