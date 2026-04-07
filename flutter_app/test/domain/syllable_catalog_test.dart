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

  test('SyllableCatalog supports optional final consonant keys', () {
    final catalog = SyllableCatalog({
      SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
      SyllableCatalog.keyOf('ㄱ', 'ㅏ', finalConsonant: 'ㄱ'): '각',
    });

    expect(catalog.glyphFor(consonant: 'ㄱ', vowel: 'ㅏ'), '가');
    expect(
      catalog.glyphFor(consonant: 'ㄱ', vowel: 'ㅏ', finalConsonant: 'ㄱ'),
      '각',
    );
    expect(
      catalog.hasCombination(
        consonant: 'ㄱ',
        vowel: 'ㅏ',
        finalConsonant: 'ㄱ',
      ),
      isTrue,
    );
    expect(
      catalog.hasCombination(
        consonant: 'ㄱ',
        vowel: 'ㅏ',
        finalConsonant: 'ㄴ',
      ),
      isTrue,
      reason: 'Falls back to CV key for unsupported finals.',
    );
  });

  test('SyllableCatalog can disable CV fallback for final lookup', () {
    final catalog = SyllableCatalog({
      SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
      SyllableCatalog.keyOf('ㄱ', 'ㅏ', finalConsonant: 'ㄱ'): '각',
    });

    expect(
      catalog.glyphFor(
        consonant: 'ㄱ',
        vowel: 'ㅏ',
        finalConsonant: 'ㄴ',
        allowCvFallback: false,
      ),
      isNull,
    );
    expect(
      catalog.hasCombination(
        consonant: 'ㄱ',
        vowel: 'ㅏ',
        finalConsonant: 'ㄴ',
        allowCvFallback: false,
      ),
      isFalse,
    );
  });
}
