import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';

const String _vowelsYaml = '''
vowels:
  - glyph: "ㅏ"
    vowel_type: core
    rr:
      recommended: "as in 'father'"
  - glyph: "ㅐ"
    vowel_type: mid_front
  - glyph: "ㅣ"
    vowel_type: core
    rr:
      target_sound: "ee; close front vowel"
''';

const String _consonantsYaml = '''
consonants:
  - glyph: "ㄱ"
    teaching_stage: base
    rr:
      recommended: "as in the k of 'ski' (no puff of air)"
  - glyph: "ㄴ"
    teaching_stage: base
  - glyph: "ㅋ"
    teaching_stage: aspirated
    rr:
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

  test('VowelYamlLoader returns only core vowels', () async {
    const loader = VowelYamlLoader();
    final vowels = await loader.loadCoreVowelsFromString(_vowelsYaml);
    expect(vowels, ['ㅏ', 'ㅣ']);
  });

  test('VowelYamlLoader returns pronunciation hints', () async {
    const loader = VowelYamlLoader();
    final hints = loader.loadVowelPronunciationsFromString(_vowelsYaml);
    expect(hints['ㅏ'], "as in 'father'");
    expect(hints['ㅣ'], 'ee; close front vowel');
  });

  test('ConsonantYamlLoader returns only base consonants', () async {
    const loader = ConsonantYamlLoader();
    final consonants = await loader.loadBaseConsonantsFromString(_consonantsYaml);
    expect(consonants, ['ㄱ', 'ㄴ']);
  });

  test('ConsonantYamlLoader returns pronunciation hints', () async {
    const loader = ConsonantYamlLoader();
    final hints = loader.loadConsonantPronunciationsFromString(_consonantsYaml);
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
