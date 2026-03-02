import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';

void main() {
  test('SyllableCatalog returns glyph for consonant-vowel pair', () {
    final catalog = SyllableCatalog({
      'ㄱ|ㅏ': '가',
      'ㄴ|ㅏ': '나',
    });

    expect(catalog.glyphFor(consonant: 'ㄱ', vowel: 'ㅏ'), '가');
    expect(catalog.glyphFor(consonant: 'ㄴ', vowel: 'ㅏ'), '나');
    expect(catalog.glyphFor(consonant: 'ㄷ', vowel: 'ㅏ'), isNull);
  });
}
