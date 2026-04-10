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

  test('FinalSoundSet extracts written final from Hangul words', () {
    expect(FinalSoundSet.writtenFinalForWord('옷'), 'ㅅ');
    expect(FinalSoundSet.writtenFinalForWord('낮'), 'ㅈ');
    expect(FinalSoundSet.writtenFinalForWord('꽃'), 'ㅊ');
    expect(FinalSoundSet.writtenFinalForWord('빛'), 'ㅊ');
    expect(FinalSoundSet.writtenFinalForWord('가'), isNull);
  });

  test('FinalSoundSet maps Hangul words to bucket and IPA', () {
    expect(FinalSoundSet.finalBucketForWord('옷'), 'ㄷ');
    expect(FinalSoundSet.finalIpaForWord('옷'), 't̚');
    expect(FinalSoundSet.finalBucketForWord('국'), 'ㄱ');
    expect(FinalSoundSet.finalIpaForWord('국'), 'k̚');
    expect(FinalSoundSet.finalBucketForWord('굴'), 'ㄹ');
    expect(FinalSoundSet.finalIpaForWord('굴'), 'l');
  });
}
