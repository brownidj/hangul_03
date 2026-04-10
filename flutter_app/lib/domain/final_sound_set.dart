class FinalSoundSet {
  const FinalSoundSet._();

  static const int _hangulSyllableBase = 0xAC00;
  static const int _hangulSyllableLast = 0xD7A3;
  static const List<String?> _jongseongByIndex = <String?>[
    null,
    'ㄱ',
    'ㄲ',
    'ㄳ',
    'ㄴ',
    'ㄵ',
    'ㄶ',
    'ㄷ',
    'ㄹ',
    'ㄺ',
    'ㄻ',
    'ㄼ',
    'ㄽ',
    'ㄾ',
    'ㄿ',
    'ㅀ',
    'ㅁ',
    'ㅂ',
    'ㅄ',
    'ㅅ',
    'ㅆ',
    'ㅇ',
    'ㅈ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
  ];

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

  static String? writtenFinalForWord(String word) {
    final String trimmed = word.trim();
    for (final rune in trimmed.runes.toList().reversed) {
      if (rune < _hangulSyllableBase || rune > _hangulSyllableLast) {
        continue;
      }
      final int syllableIndex = rune - _hangulSyllableBase;
      final int jongseongIndex = syllableIndex % 28;
      return _jongseongByIndex[jongseongIndex];
    }
    return null;
  }

  static String? finalBucketForWord(String word) {
    final String? written = writtenFinalForWord(word);
    if (written == null) {
      return null;
    }
    return finalBucketForWritten(written);
  }

  static String? finalIpaForWord(String word) {
    final String? bucket = finalBucketForWord(word);
    if (bucket == null) {
      return null;
    }
    return bucketToIpa[bucket];
  }
}
