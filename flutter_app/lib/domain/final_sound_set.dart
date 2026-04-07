class FinalSoundSet {
  const FinalSoundSet._();

  static const Set<String> taughtBasics = {
    'ㄱ',
    'ㄴ',
    'ㄷ',
    'ㄹ',
    'ㅁ',
    'ㅂ',
    'ㅇ',
  };

  static const Map<String, String> writtenToFinalBucket = {
    'ㄱ': 'ㄱ',
    'ㅋ': 'ㄱ',
    'ㄲ': 'ㄱ',
    'ㄴ': 'ㄴ',
    'ㄷ': 'ㄷ',
    'ㅌ': 'ㄷ',
    'ㅅ': 'ㄷ',
    'ㅆ': 'ㄷ',
    'ㅈ': 'ㄷ',
    'ㅊ': 'ㄷ',
    'ㅎ': 'ㄷ',
    'ㄹ': 'ㄹ',
    'ㅁ': 'ㅁ',
    'ㅂ': 'ㅂ',
    'ㅍ': 'ㅂ',
    'ㅇ': 'ㅇ',
  };

  static const Map<String, String> bucketToIpa = {
    'ㄱ': 'k̚',
    'ㄴ': 'n',
    'ㄷ': 't̚',
    'ㄹ': 'l',
    'ㅁ': 'm',
    'ㅂ': 'p̚',
    'ㅇ': 'ŋ',
  };

  static String? finalBucketForWritten(String glyph) {
    return writtenToFinalBucket[glyph];
  }

  static String? finalIpaForWritten(String glyph) {
    final String? bucket = finalBucketForWritten(glyph);
    if (bucket == null) {
      return null;
    }
    return bucketToIpa[bucket];
  }
}
