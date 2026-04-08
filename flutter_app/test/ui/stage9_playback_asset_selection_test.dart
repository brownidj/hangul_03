import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/stage9_audio_test_data.dart';

class _PlaybackRecord {
  const _PlaybackRecord({
    required this.glyph,
    required this.preferredWpm,
    required this.resolvedPath,
  });

  final String glyph;
  final List<int> preferredWpm;
  final String? resolvedPath;
}

class _RecordingAudioAssetPlayer extends AudioAssetPlayer {
  final List<_PlaybackRecord> records = [];

  @override
  Future<bool> playGlyph(String glyph, List<int> preferredWpm) async {
    final String? resolvedPath =
        await resolveAssetPathForTesting(glyph, preferredWpm);
    records.add(
      _PlaybackRecord(
        glyph: glyph,
        preferredWpm: List<int>.from(preferredWpm),
        resolvedPath: resolvedPath,
      ),
    );
    return resolvedPath != null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PlayController selects the expected Stage 9 WAV for every combination',
      () async {
    final combinations = await loadStage9AudioCombinations();
    expect(combinations, isNotEmpty);
    final Map<String, String> audioIndex = await loadAudioIndexMap();

    final recordingPlayer = _RecordingAudioAssetPlayer();
    final selection = AudioSelection(
      selectedWpm: 120,
      fallbackWpm: AudioConstants.preferredWpm,
    );
    final controller = PlayController(
      loader: const SyllableYamlLoader(),
      audioPlayer: recordingPlayer,
      cacheStore: AudioCacheStore(),
      ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
      ttsService: TtsService(),
      selection: selection,
    );

    for (final combo in combinations) {
      await controller.playGlyph(combo.glyph);
      expect(controller.error, isNull);

      final _PlaybackRecord record = recordingPlayer.records.last;
      final String indexKey = '${combo.glyph}|120';
      final String? expectedPath = audioIndex[indexKey];
      expect(expectedPath, isNotNull);
      expect(record.glyph, combo.glyph);
      expect(record.preferredWpm, selection.buildPreferenceList());
      expect(
        record.resolvedPath,
        expectedPath,
        reason:
            'Wrong playback asset for ${combo.consonant}|${combo.vowel}|${combo.finalConsonant} (${combo.glyph}).',
      );
    }
  });
}
