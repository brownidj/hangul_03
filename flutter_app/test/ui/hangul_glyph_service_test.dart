import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/ui/services/hangul_glyph_service.dart';

class _FakeSyllableYamlLoader extends SyllableYamlLoader {
  _FakeSyllableYamlLoader(this._catalog);

  final SyllableCatalog _catalog;

  @override
  Future<SyllableCatalog> loadCatalog() async {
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
}
