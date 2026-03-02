@Deprecated('Use GlyphCycle instead.')
class VowelCycle {
  VowelCycle(this._vowels) {
    if (_vowels.isEmpty) {
      throw ArgumentError('Vowel list cannot be empty');
    }
  }

  final List<String> _vowels;
  int _index = 0;

  List<String> get vowels => List.unmodifiable(_vowels);

  String get current => _vowels[_index];

  void next() {
    _index = (_index + 1) % _vowels.length;
  }

  void previous() {
    _index = (_index - 1 + _vowels.length) % _vowels.length;
  }
}
