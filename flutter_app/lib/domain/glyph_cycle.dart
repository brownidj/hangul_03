class GlyphCycle {
  GlyphCycle(this._glyphs) {
    if (_glyphs.isEmpty) {
      throw ArgumentError('Glyph list cannot be empty');
    }
  }

  final List<String> _glyphs;
  int _index = 0;

  List<String> get glyphs => List.unmodifiable(_glyphs);

  String get current => _glyphs[_index];

  void resetToFirst() {
    _index = 0;
  }

  void resetToLast() {
    _index = _glyphs.length - 1;
  }

  bool next() {
    final int nextIndex = (_index + 1) % _glyphs.length;
    final bool wrapped = nextIndex == 0 && _glyphs.length > 1;
    _index = nextIndex;
    return wrapped;
  }

  bool previous() {
    final int prevIndex = (_index - 1 + _glyphs.length) % _glyphs.length;
    final bool wrapped = prevIndex == _glyphs.length - 1 && _glyphs.length > 1;
    _index = prevIndex;
    return wrapped;
  }
}
