import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/glyph_cycle.dart';

void main() {
  test('GlyphCycle wraps on next and previous', () {
    final cycle = GlyphCycle(['a', 'b', 'c']);

    expect(cycle.current, 'a');
    expect(cycle.next(), isFalse);
    expect(cycle.current, 'b');
    expect(cycle.next(), isFalse);
    expect(cycle.current, 'c');
    expect(cycle.next(), isTrue);
    expect(cycle.current, 'a');

    expect(cycle.previous(), isTrue);
    expect(cycle.current, 'c');
    expect(cycle.previous(), isFalse);
    expect(cycle.current, 'b');
  });

  test('GlyphCycle can reset to first and last', () {
    final cycle = GlyphCycle(['a', 'b', 'c']);

    cycle.resetToLast();
    expect(cycle.current, 'c');

    cycle.resetToFirst();
    expect(cycle.current, 'a');
  });
}
