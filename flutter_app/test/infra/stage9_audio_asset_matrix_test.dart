import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'dart:io';

import '../helpers/stage9_audio_test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stage 9 combinations resolve to indexed WAV assets at 120 WPM',
      () async {
    final combinations = await loadStage9AudioCombinations();
    expect(combinations, isNotEmpty);

    final Map<String, String> audioIndex = await loadAudioIndexMap();
    final player = AudioAssetPlayer();

    for (final combo in combinations) {
      final String indexKey = '${combo.glyph}|120';
      final String? expectedPath = audioIndex[indexKey];
      expect(
        expectedPath,
        isNotNull,
        reason:
            'Missing audio index entry for $indexKey (${combo.consonant}|${combo.vowel}|${combo.finalConsonant}).',
      );

      final String? resolved = await player.resolveAssetPathForTesting(
        combo.glyph,
        AudioConstants.preferredWpm,
      );
      expect(
        resolved,
        expectedPath,
        reason:
            'Resolved wrong asset for ${combo.consonant}|${combo.vowel}|${combo.finalConsonant} (${combo.glyph}).',
      );

      expect(
        File('assets/$expectedPath').existsSync(),
        isTrue,
        reason: 'Missing WAV asset file assets/$expectedPath',
      );
    }
  });
}
