import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/play_mode.dart';

void main() {
  test('resolvePlayMode returns none when both inactive', () {
    expect(resolvePlayMode(leadingActive: false, vowelActive: false),
        PlayMode.none);
  });

  test('resolvePlayMode returns leadingOnly when only leading active', () {
    expect(resolvePlayMode(leadingActive: true, vowelActive: false),
        PlayMode.leadingOnly);
  });

  test('resolvePlayMode returns vowelOnly when only vowel active', () {
    expect(resolvePlayMode(leadingActive: false, vowelActive: true),
        PlayMode.vowelOnly);
  });

  test('resolvePlayMode returns syllable when both active', () {
    expect(resolvePlayMode(leadingActive: true, vowelActive: true),
        PlayMode.syllable);
  });
}
