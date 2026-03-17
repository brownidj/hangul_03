class SyllableCatalog {
  SyllableCatalog(this._map) {
    if (_map.isEmpty) {
      throw ArgumentError('Syllable catalog cannot be empty');
    }
    for (final key in _map.keys) {
      final parts = key.split('|');
      if (parts.length != 2) {
        continue;
      }
      final consonant = parts[0];
      final vowel = parts[1];
      (_vowelsByConsonant[consonant] ??= <String>{}).add(vowel);
      (_consonantsByVowel[vowel] ??= <String>{}).add(consonant);
    }
  }

  final Map<String, String> _map;
  final Map<String, Set<String>> _vowelsByConsonant = {};
  final Map<String, Set<String>> _consonantsByVowel = {};

  String? glyphFor({required String consonant, required String vowel}) {
    return _map[_key(consonant, vowel)];
  }

  bool hasCombination({required String consonant, required String vowel}) {
    return _map.containsKey(_key(consonant, vowel));
  }

  Set<String> vowelsForConsonant(String consonant) {
    return _vowelsByConsonant[consonant] ?? const <String>{};
  }

  Set<String> consonantsForVowel(String vowel) {
    return _consonantsByVowel[vowel] ?? const <String>{};
  }

  static String keyOf(String consonant, String vowel) => _key(consonant, vowel);

  static String _key(String consonant, String vowel) => '$consonant|$vowel';
}
