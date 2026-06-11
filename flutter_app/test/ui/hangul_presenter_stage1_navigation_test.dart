import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/accent.dart';
import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';

import 'helpers/hangul_presenter_stage_harness.dart';

class _RecordingHangulUIService extends HangulUIService {
  _RecordingHangulUIService({
    required super.verticalVowelController,
    required super.consonantController,
    required super.horizontalVowelController,
    required super.playEffects,
  });

  final List<String> playedSelections = <String>[];

  @override
  void onPlayTapped({
    required bool leadingActive,
    required bool verticalVowelActive,
    required bool horizontalVowelActive,
    String? syllableGlyph,
  }) {
    if (!leadingActive && !verticalVowelActive && !horizontalVowelActive) {
      return;
    }
    final String vowel = horizontalVowelActive
        ? horizontalVowelController.currentVowel
        : verticalVowelController.currentVowel;
    playedSelections.add('${consonantController.currentConsonant}|$vowel');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stage 1 advances vertical then horizontal and loops', () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1', 'v2'],
      horizontal: ['h1', 'h2'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'D',
      },
    );

    await harness.loadControllers(consonantLoads: 6);

    expect(harness.presenter.stage1NavEnabled, isFalse);
    expect(harness.presenter.playHasBeenClicked, isFalse);
    expect(harness.presenter.verticalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelActive, isFalse);
    expect(harness.presenter.verticalVowelGlyph, 'v1');
    expect(harness.presenter.horizontalVowelGlyph, 'h1');

    harness.presenter.onPlayTapped();
    expect(harness.presenter.stage1NavEnabled, isTrue);
    expect(harness.presenter.playHasBeenClicked, isTrue);

    harness.presenter.onNextStage1();
    expect(harness.presenter.verticalVowelActive, isTrue);
    expect(harness.presenter.verticalVowelGlyph, 'v2');
    expect(harness.presenter.playHasBeenClicked, isTrue);

    harness.presenter.onNextStage1();
    expect(harness.presenter.verticalVowelActive, isFalse);
    expect(harness.presenter.horizontalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelGlyph, 'h1');

    harness.presenter.onNextStage1();
    expect(harness.presenter.horizontalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelGlyph, 'h2');

    harness.presenter.onNextStage1();
    expect(harness.presenter.verticalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelActive, isFalse);
    expect(harness.presenter.verticalVowelGlyph, 'v1');
  });

  test('Stage 1 previous switches panels and lands on last vowel', () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1', 'v2'],
      horizontal: ['h1', 'h2'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'D',
      },
    );

    await harness.loadControllers();

    harness.presenter.onPlayTapped();
    expect(harness.presenter.stage1NavEnabled, isTrue);
    expect(harness.presenter.playHasBeenClicked, isTrue);

    harness.presenter.onPreviousStage1();
    expect(harness.presenter.verticalVowelActive, isFalse);
    expect(harness.presenter.horizontalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelGlyph, 'h2');

    harness.presenter.onPreviousStage1();
    expect(harness.presenter.horizontalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelGlyph, 'h1');

    harness.presenter.onPreviousStage1();
    expect(harness.presenter.verticalVowelActive, isTrue);
    expect(harness.presenter.horizontalVowelActive, isFalse);
    expect(harness.presenter.verticalVowelGlyph, 'v2');
  });

  test(
    'Stage 1 next replays the final allowed selection after skip-unavailable',
    () async {
      final vowelLoader = FakeVowelYamlLoader(
        vertical: const ['v1', 'v2'],
        horizontal: const ['h1'],
      );
      final consonantLoader = FakeConsonantYamlLoader(
        baseConsonants: const ['ㄱ'],
      );
      final syllableLoader = FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
          SyllableCatalog.keyOf('ㄱ', 'h1'): 'B',
        }),
      );
      final verticalController = VerticalVowelController(loader: vowelLoader);
      final horizontalController =
          HorizontalVowelController(loader: vowelLoader);
      final consonantController = ConsonantController(loader: consonantLoader);
      final audioSelection = AudioSelection(
        selectedWpm: 120,
        fallbackWpm: AudioConstants.preferredWpm,
      );
      final playController = PlayController(
        loader: syllableLoader,
        audioPlayer: AudioAssetPlayer(),
        cacheStore: AudioCacheStore(),
        ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
        ttsService: TtsService(),
        selection: audioSelection,
      );
      final uiService = _RecordingHangulUIService(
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
      );

      await verticalController.load();
      await horizontalController.load();
      await consonantController.load();
      await Future<void>.delayed(Duration.zero);

      presenter.onPlayTapped();
      uiService.playedSelections.clear();

      presenter.onNextStage1();

      expect(presenter.horizontalVowelActive, isTrue);
      expect(presenter.horizontalVowelGlyph, 'h1');
      expect(uiService.playedSelections, contains('ㄱ|h1'));
      expect(uiService.playedSelections, isNot(contains('ㄱ|v2')));
    },
  );

  test(
    'Anchored vowel consonant stepping auto-plays after first play',
    () async {
      final vowelLoader = FakeVowelYamlLoader(
        vertical: const ['v1'],
        horizontal: const ['h1'],
      );
      final consonantLoader = FakeConsonantYamlLoader(
        baseConsonants: const ['ㄱ', 'ㄴ'],
      );
      final syllableLoader = FakeSyllableYamlLoader(
        SyllableCatalog({
          SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
          SyllableCatalog.keyOf('ㄴ', 'v1'): 'B',
        }),
      );
      final verticalController = VerticalVowelController(loader: vowelLoader);
      final horizontalController =
          HorizontalVowelController(loader: vowelLoader);
      final consonantController = ConsonantController(loader: consonantLoader);
      final audioSelection = AudioSelection(
        selectedWpm: 120,
        fallbackWpm: AudioConstants.preferredWpm,
      );
      final playController = PlayController(
        loader: syllableLoader,
        audioPlayer: AudioAssetPlayer(),
        cacheStore: AudioCacheStore(),
        ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
        ttsService: TtsService(),
        selection: audioSelection,
      );
      final uiService = _RecordingHangulUIService(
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
      );

      await verticalController.load();
      await horizontalController.load();
      await consonantController.load();
      await Future<void>.delayed(Duration.zero);
      presenter.applySettings(
        wpm: 120,
        accent: Accent.british,
        leadingAnchorSelected: false,
        verticalVowelAnchorSelected: true,
        horizontalVowelAnchorSelected: false,
        terminatingAnchorSelected: false,
      );
      expect(presenter.verticalVowelAnchorSelected, isTrue);

      presenter.onPlayTapped();
      uiService.playedSelections.clear();

      presenter.onNextConsonant();
      await Future<void>.delayed(Duration.zero);

      expect(presenter.consonantGlyph, 'ㄴ');
      expect(uiService.playedSelections, contains('ㄴ|v1'));
    },
  );
}
