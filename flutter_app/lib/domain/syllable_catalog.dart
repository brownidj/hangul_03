class SyllableCatalog {
  SyllableCatalog(this._map) {
    if (_map.isEmpty) {
      throw ArgumentError('Syllable catalog cannot be empty');
    }
  }

  final Map<String, String> _map;

  String? glyphFor({required String consonant, required String vowel}) {
    return _map[_key(consonant, vowel)];
  }

  static String keyOf(String consonant, String vowel) => _key(consonant, vowel);

  static String _key(String consonant, String vowel) => '$consonant|$vowel';
}
