import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/final_sound_set.dart';

void main() {
  test('FinalSoundSet has the expected taught basics', () {
    expect(
      FinalSoundSet.taughtBasics,
      {'ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅇ'},
    );
  });

  test('FinalSoundSet maps ㄷ bucket spellings to clipped t', () {
    for (final glyph in ['ㄷ', 'ㅌ', 'ㅅ', 'ㅆ', 'ㅈ', 'ㅊ', 'ㅎ']) {
      expect(FinalSoundSet.finalBucketForWritten(glyph), 'ㄷ');
      expect(FinalSoundSet.finalIpaForWritten(glyph), 't̚');
    }
  });

  test('FinalSoundSet maps 7 bucket finals to IPA', () {
    expect(FinalSoundSet.finalIpaForWritten('ㄱ'), 'k̚');
    expect(FinalSoundSet.finalIpaForWritten('ㄴ'), 'n');
    expect(FinalSoundSet.finalIpaForWritten('ㄹ'), 'l');
    expect(FinalSoundSet.finalIpaForWritten('ㅁ'), 'm');
    expect(FinalSoundSet.finalIpaForWritten('ㅂ'), 'p̚');
    expect(FinalSoundSet.finalIpaForWritten('ㅇ'), 'ŋ');
  });
}
