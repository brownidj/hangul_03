import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/final_yaml_loader.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/final_consonant_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'hangul_presenter_stage_harness.dart';
import 'hangul_presenter_stage_test_helpers.dart';

class PlaybackRecord {
  const PlaybackRecord({
    required this.glyph,
    required this.preferredWpm,
    required this.resolvedPath,
  });

  final String glyph;
  final List<int> preferredWpm;
  final String? resolvedPath;
}

class RecordingAudioAssetPlayer extends AudioAssetPlayer {
  final List<PlaybackRecord> records = <PlaybackRecord>[];

  @override
  Future<bool> playGlyph(String glyph, List<int> preferredWpm) async {
    final String? resolvedPath =
        await resolveAssetPathForTesting(glyph, preferredWpm);
    records.add(
      PlaybackRecord(
        glyph: glyph,
        preferredWpm: List<int>.from(preferredWpm),
        resolvedPath: resolvedPath,
      ),
    );
    return resolvedPath != null;
  }
}

class RecordingHangulUiService extends HangulUIService {
  RecordingHangulUiService({
    required super.verticalVowelController,
    required super.consonantController,
    required super.horizontalVowelController,
    required super.playEffects,
  });
}

class LessonPlaybackFixture {
  LessonPlaybackFixture({
    required this.presenter,
    required this.audioPlayer,
    required this.audioSelection,
  });

  final HangulPresenter presenter;
  final RecordingAudioAssetPlayer audioPlayer;
  final AudioSelection audioSelection;
}

class FakeFinalYamlLoader extends FinalYamlLoader {
  FakeFinalYamlLoader(this.finals);

  final List<String> finals;

  @override
  Future<List<String>> loadBatchimBasicsFinals() async {
    return finals;
  }
}

Future<LessonPlaybackFixture> buildAlignmentFixture() async {
  final vowelLoader = FakeVowelYamlLoader(
    vertical: const <String>['v1'],
    horizontal: const <String>['h1'],
    verticalStage2: const <String>['v2'],
    horizontalStage2: const <String>['h2'],
    stage3Vertical: const <String>['vb'],
    stage5Vertical: const <String>['vy1'],
    stage6Vertical: const <String>['vy2'],
    stage7Vertical: const <String>['vw1'],
    stage8Vertical: const <String>['vw2'],
  );
  final consonantLoader = FakeConsonantYamlLoader(
    baseConsonants: const <String>['ㄱ', 'ㄴ'],
    aspiratedConsonants: const <String>['ㅋ'],
  );
  final syllableLoader = FakeSyllableYamlLoader(
    SyllableCatalog(<String, String>{
      SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
      SyllableCatalog.keyOf('ㄴ', 'v1'): '나',
      SyllableCatalog.keyOf('ㅋ', 'v1'): '카',
      SyllableCatalog.keyOf('ㄱ', 'v2'): '기',
      SyllableCatalog.keyOf('ㄴ', 'v2'): '니',
      SyllableCatalog.keyOf('ㅋ', 'v2'): '키',
      SyllableCatalog.keyOf('ㄱ', 'vb'): '개',
      SyllableCatalog.keyOf('ㄴ', 'vb'): '내',
      SyllableCatalog.keyOf('ㅋ', 'vb'): '캐',
      SyllableCatalog.keyOf('ㄱ', 'vy1'): '갸',
      SyllableCatalog.keyOf('ㄴ', 'vy1'): '냐',
      SyllableCatalog.keyOf('ㅋ', 'vy1'): '캬',
      SyllableCatalog.keyOf('ㄱ', 'vy2'): '걔',
      SyllableCatalog.keyOf('ㄴ', 'vy2'): '냬',
      SyllableCatalog.keyOf('ㅋ', 'vy2'): '컈',
      SyllableCatalog.keyOf('ㄱ', 'vw1'): '과',
      SyllableCatalog.keyOf('ㄴ', 'vw1'): '놔',
      SyllableCatalog.keyOf('ㅋ', 'vw1'): '콰',
      SyllableCatalog.keyOf('ㄱ', 'vw2'): '괘',
      SyllableCatalog.keyOf('ㄴ', 'vw2'): '놰',
      SyllableCatalog.keyOf('ㅋ', 'vw2'): '쾌',
      SyllableCatalog.keyOf('ㄱ', 'v1', finalConsonant: 'ㄱ'): '각',
      SyllableCatalog.keyOf('ㄴ', 'v1', finalConsonant: 'ㄱ'): '낙',
      SyllableCatalog.keyOf('ㅋ', 'v1', finalConsonant: 'ㄱ'): '칵',
    }),
  );

  return buildCustomAlignmentFixture(
    vowelLoader: vowelLoader,
    consonantLoader: consonantLoader,
    syllableLoader: syllableLoader,
  );
}

Future<LessonPlaybackFixture> buildCustomAlignmentFixture({
  required FakeVowelYamlLoader vowelLoader,
  required FakeConsonantYamlLoader consonantLoader,
  required FakeSyllableYamlLoader syllableLoader,
  FinalConsonantController? finalConsonantController,
}) async {
  final verticalController = VerticalVowelController(loader: vowelLoader);
  final horizontalController = HorizontalVowelController(loader: vowelLoader);
  final consonantController = ConsonantController(loader: consonantLoader);
  final audioSelection = AudioSelection(
    selectedWpm: 120,
    fallbackWpm: AudioConstants.preferredWpm,
  );
  final audioPlayer = RecordingAudioAssetPlayer();
  final playController = PlayController(
    loader: syllableLoader,
    audioPlayer: audioPlayer,
    cacheStore: AudioCacheStore(),
    ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
    ttsService: TtsService(),
    selection: audioSelection,
  );
  final uiService = RecordingHangulUiService(
    verticalVowelController: verticalController,
    consonantController: consonantController,
    horizontalVowelController: horizontalController,
    playEffects: PlayEffects(playController: playController),
  );

  final presenter = HangulPresenter(
    verticalVowelController: verticalController,
    consonantController: consonantController,
    horizontalVowelController: horizontalController,
    uiService: uiService,
    audioSelection: audioSelection,
    syllableLoader: syllableLoader,
    consonantLoader: consonantLoader,
    vowelLoader: vowelLoader,
    settingsStore: FakeSettingsStore(),
    finalConsonantController: finalConsonantController,
  );

  await verticalController.load();
  await horizontalController.load();
  await consonantController.load();
  await settleStageTransition();

  return LessonPlaybackFixture(
    presenter: presenter,
    audioPlayer: audioPlayer,
    audioSelection: audioSelection,
  );
}

Future<void> waitForRecordCount(
  RecordingAudioAssetPlayer player,
  int target,
) async {
  for (var i = 0; i < 40; i++) {
    if (player.records.length >= target) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  fail('Timed out waiting for playback record count $target.');
}

Future<void> selectStage(HangulPresenter presenter, int stageIndex) async {
  presenter.onSelectStage(stageIndex);
  await settleStageTransition();
  await settleStageTransition();
}

Future<void> selectConsonant(HangulPresenter presenter, String target) async {
  for (var i = 0; i < 12; i++) {
    if (presenter.consonantGlyph == target) {
      return;
    }
    presenter.onNextConsonant();
    await settleStageTransition();
  }
  fail('Could not select consonant $target.');
}

Future<void> selectVerticalVowel(
    HangulPresenter presenter, String target) async {
  presenter.setVerticalVowelActive(true);
  presenter.setHorizontalVowelActive(false);
  for (var i = 0; i < 24; i++) {
    if (presenter.verticalVowelGlyph == target) {
      return;
    }
    presenter.onNextVerticalVowel();
    await settleStageTransition();
  }
  fail('Could not select vertical vowel $target.');
}

Future<void> selectFinalConsonant(
    HangulPresenter presenter, String target) async {
  for (var i = 0; i < 16; i++) {
    if (presenter.terminatingConsonantGlyph == target) {
      return;
    }
    presenter.onNextTerminatingConsonant();
    await settleStageTransition();
  }
  fail('Could not select final consonant $target.');
}
