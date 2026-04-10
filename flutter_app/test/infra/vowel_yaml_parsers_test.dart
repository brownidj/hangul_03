import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/hangul_errors.dart';
import 'package:hangul_02/infra/vowel_yaml_parsers.dart';

const Map<int, String> _stageAliases = <int, String>{
  1: 'starter',
  5: 'y_vowels_1',
};

const String _vowelsYaml = '''
vowels:
  - glyph: "ㅏ"
    stem_orientation: vertical
    teaching_stage: 1
    romanization: "a"
    rr_sets:
      british:
        recommended: "as in cat"
  - glyph: "ㅑ"
    stem_orientation: down
    teaching_stage: y_vowels_1
    rr_sets:
      australian:
        target_sound: "yah"
''';

const String _emptyRomanizationYaml = '''
vowels:
  - glyph: "ㅏ"
    stem_orientation: vertical
    teaching_stage: 1
''';

void main() {
  test('teaching stage aliases are honored when filtering', () {
    final vowels = VowelYamlParsers.parseVowels(_vowelsYaml);
    final filtered = VowelYamlParsers.loadByTeachingStagesAndOrientation(
      vowels,
      const <int>{5},
      'vertical',
      _stageAliases,
    );
    expect(filtered, <String>['ㅑ']);
  });

  test('stem orientation accepts down/up aliases', () {
    expect(VowelYamlParsers.stemOrientationMatches('down', 'vertical'), isTrue);
    expect(
      VowelYamlParsers.stemOrientationMatches('up', 'horizontal'),
      isTrue,
    );
  });

  test('pronunciation loader falls back to target_sound when needed', () {
    final vowels = VowelYamlParsers.parseVowels(_vowelsYaml);
    final hints = VowelYamlParsers.loadPronunciations(vowels, 'australian');
    expect(hints['ㅑ'], 'yah');
    expect(hints['ㅏ'], 'as in cat');
  });

  test('romanization map throws on empty dataset', () {
    final vowels = VowelYamlParsers.parseVowels(_emptyRomanizationYaml);
    expect(
      () => VowelYamlParsers.loadRomanizationMap(vowels),
      throwsA(isA<HangulError>()),
    );
  });
}
