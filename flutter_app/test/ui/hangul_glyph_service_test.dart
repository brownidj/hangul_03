import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/ui/services/hangul_glyph_service.dart';

class _FakeSyllableYamlLoader extends SyllableYamlLoader {
  _FakeSyllableYamlLoader(this._catalog, {SyllableCatalog? specialCatalog})
      : _specialCatalog = specialCatalog;

  final SyllableCatalog _catalog;
  final SyllableCatalog? _specialCatalog;

  @override
  Future<SyllableCatalog> loadCatalog() async {
    return _catalog;
  }

  @override
  Future<SyllableCatalog> loadCatalogWithTags(Set<String> includeTags) async {
    if (includeTags.contains('special') && _specialCatalog != null) {
      return _specialCatalog!;
    }
    return _catalog;
  }
}

void main() {
  test('getGlyph returns consonant when leading only', () {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
        }),
      ),
    );

    final glyph = service.getGlyph(
      consonant: 'ㄱ',
      verticalVowel: 'ㅏ',
      horizontalVowel: 'ㅗ',
      leadingActive: true,
      verticalVowelActive: false,
      horizontalVowelActive: false,
    );

    expect(glyph, 'ㄱ');
  });

  test('getGlyph returns vowel when vowel only', () {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
        }),
      ),
    );

    final glyph = service.getGlyph(
      consonant: 'ㄱ',
      verticalVowel: 'ㅏ',
      horizontalVowel: 'ㅗ',
      leadingActive: false,
      verticalVowelActive: true,
      horizontalVowelActive: false,
    );

    expect(glyph, 'ㅏ');
  });

  test('getGlyph returns empty until catalog is loaded for syllable', () async {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
        }),
      ),
    );

    final before = service.getGlyph(
      consonant: 'ㄱ',
      verticalVowel: 'ㅏ',
      horizontalVowel: 'ㅗ',
      leadingActive: true,
      verticalVowelActive: true,
      horizontalVowelActive: false,
    );
    expect(before, '');

    await service.ensureCatalogLoaded();

    final after = service.getGlyph(
      consonant: 'ㄱ',
      verticalVowel: 'ㅏ',
      horizontalVowel: 'ㅗ',
      leadingActive: true,
      verticalVowelActive: true,
      horizontalVowelActive: false,
    );
    expect(after, '가');
  });

  test('ensureCatalogLoaded uses allowed-only by default', () async {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
        }),
        specialCatalog: SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
          SyllableCatalog.keyOf('ㄴ', 'ㅒ'): '냬',
        }),
      ),
    );

    await service.ensureCatalogLoaded();

    expect(
      service.hasAllowedCombination(consonant: 'ㄱ', vowel: 'ㅏ'),
      isTrue,
    );
    expect(
      service.hasAllowedCombination(consonant: 'ㄴ', vowel: 'ㅒ'),
      isFalse,
    );
  });

  test('includeSpecialSyllables reloads catalog with special combinations',
      () async {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
        }),
        specialCatalog: SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
          SyllableCatalog.keyOf('ㄴ', 'ㅒ'): '냬',
        }),
      ),
    );

    await service.ensureCatalogLoaded();
    expect(
      service.hasAllowedCombination(consonant: 'ㄴ', vowel: 'ㅒ'),
      isFalse,
    );

    service.setIncludeSpecialSyllables(true);
    await service.ensureCatalogLoaded();

    expect(
      service.hasAllowedCombination(consonant: 'ㄴ', vowel: 'ㅒ'),
      isTrue,
    );
  });

  test('getGlyph resolves CVC when final consonant is active', () async {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
          SyllableCatalog.keyOf('ㄱ', 'ㅏ', finalConsonant: 'ㄱ'): '각',
        }),
      ),
    );

    await service.ensureCatalogLoaded();
    final glyph = service.getGlyph(
      consonant: 'ㄱ',
      verticalVowel: 'ㅏ',
      horizontalVowel: 'ㅗ',
      leadingActive: true,
      verticalVowelActive: true,
      horizontalVowelActive: false,
      terminatingActive: true,
      finalConsonant: 'ㄱ',
    );

    expect(glyph, '각');
  });

  test('getGlyph does not fall back to CV when strictFinalRequired is true',
      () async {
    final service = HangulGlyphService(
      loader: _FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가',
        }),
      ),
    );

    await service.ensureCatalogLoaded();
    final glyph = service.getGlyph(
      consonant: 'ㄱ',
      verticalVowel: 'ㅏ',
      horizontalVowel: 'ㅗ',
      leadingActive: true,
      verticalVowelActive: true,
      horizontalVowelActive: false,
      terminatingActive: true,
      finalConsonant: 'ㄱ',
      strictFinalRequired: true,
    );

    expect(glyph, '');
  });
}
