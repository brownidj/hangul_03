import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/infra/audio_constants.dart';

void main() {
  test('buildPreferenceList puts 120 immediately after selected 160', () {
    final selection = AudioSelection(
      selectedWpm: 160,
      fallbackWpm: AudioConstants.preferredWpm,
    );

    final List<int> prefs = selection.buildPreferenceList();
    expect(prefs, isNotEmpty);
    expect(prefs.first, 160);
    expect(prefs[1], 120);
    expect(prefs.toSet().length, prefs.length);
  });

  test('buildPreferenceList keeps selected wpm first for non-160 values', () {
    final selection = AudioSelection(
      selectedWpm: 40,
      fallbackWpm: AudioConstants.preferredWpm,
    );

    final List<int> prefs = selection.buildPreferenceList();
    expect(prefs.first, 40);
    expect(prefs.toSet().length, prefs.length);
  });
}
