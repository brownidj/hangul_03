class SyllableCatalog {
  SyllableCatalog(this._map) {
    if (_map.isEmpty) {
      throw ArgumentError('Syllable catalog cannot be empty');
    }
    for (final key in _map.keys) {
      final parts = key.split('|');
      if (parts.length < 2 || parts.length > 3) {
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

  String? glyphFor({
    required String consonant,
    required String vowel,
    String? finalConsonant,
    bool allowCvFallback = true,
  }) {
    if (finalConsonant != null && finalConsonant.isNotEmpty) {
      final String? cvc = _map[_key(consonant, vowel, finalConsonant)];
      if (cvc != null) {
        return cvc;
      }
      if (!allowCvFallback) {
        return null;
      }
    }
    return _map[_key(consonant, vowel)];
  }

  bool hasCombination({
    required String consonant,
    required String vowel,
    String? finalConsonant,
    bool allowCvFallback = true,
  }) {
    if (finalConsonant != null && finalConsonant.isNotEmpty) {
      if (_map.containsKey(_key(consonant, vowel, finalConsonant))) {
        return true;
      }
      if (!allowCvFallback) {
        return false;
      }
    }
    return _map.containsKey(_key(consonant, vowel));
  }

  Set<String> vowelsForConsonant(String consonant) {
    return _vowelsByConsonant[consonant] ?? const <String>{};
  }

  Set<String> consonantsForVowel(String vowel) {
    return _consonantsByVowel[vowel] ?? const <String>{};
  }

  static String keyOf(
    String consonant,
    String vowel, {
    String? finalConsonant,
  }) =>
      _key(consonant, vowel, finalConsonant);

  static String _key(String consonant, String vowel, [String? finalConsonant]) {
    if (finalConsonant == null || finalConsonant.isEmpty) {
      return '$consonant|$vowel';
    }
    return '$consonant|$vowel|$finalConsonant';
  }
}
