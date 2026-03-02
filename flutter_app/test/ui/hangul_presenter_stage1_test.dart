import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';

class _FakeConsonantYamlLoader extends ConsonantYamlLoader {
  @override
  Future<List<String>> loadBaseConsonants() async {
    return ['ㄱ'];
  }

  @override
  Future<Map<String, String>> loadConsonantPronunciations(
    String accent,
  ) async {
    return {'ㄱ': "as in the k of 'ski' (no puff of air)"};
  }
}

class _FakeSyllableYamlLoader extends SyllableYamlLoader {
  _FakeSyllableYamlLoader(this._catalog);

  final SyllableCatalog _catalog;

  @override
  Future<SyllableCatalog> loadCatalog() async {
    return _catalog;
  }
}

class _FakeVowelYamlLoader extends VowelYamlLoader {
  _FakeVowelYamlLoader({
    required this.vertical,
    required this.horizontal,
  });

  final List<String> vertical;
  final List<String> horizontal;

  @override
  Future<List<String>> loadVowelsByTeachingStageAndOrientation(
    int teachingStage,
    String orientation,
  ) async {
    return orientation == 'vertical' ? vertical : horizontal;
  }

  @override
  Future<Map<String, String>> loadVowelPronunciations(
    String accent,
  ) async {
    return {
      for (final vowel in [...vertical, ...horizontal])
        vowel: 'hint for $vowel',
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stage 1 advances vertical then horizontal and loops', () async {
    final syllableLoader = _FakeSyllableYamlLoader(
      SyllableCatalog({
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'D',
      }),
    );
    final vowelLoader = _FakeVowelYamlLoader(
      vertical: ['v1', 'v2'],
      horizontal: ['h1', 'h2'],
    );
    final verticalController =
        VerticalVowelController(loader: vowelLoader, teachingStage: 1);
    final horizontalController = HorizontalVowelController(
      loader: vowelLoader,
      teachingStage: 1,
    );
    final consonantController =
        ConsonantController(loader: _FakeConsonantYamlLoader());
    final audioSelection = AudioSelection(
      selectedWpm: 120,
      fallbackWpm: AudioConstants.preferredWpm,
    );
    final playController = PlayController(
      loader: const SyllableYamlLoader(),
      audioPlayer: AudioAssetPlayer(),
      cacheStore: AudioCacheStore(),
      ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
      ttsService: TtsService(),
      selection: audioSelection,
    );
    final playEffects = PlayEffects(playController: playController);
    final uiService = HangulUIService(
      verticalVowelController: verticalController,
      consonantController: consonantController,
      horizontalVowelController: horizontalController,
      playEffects: playEffects,
    );
    final presenter = HangulPresenter(
      verticalVowelController: verticalController,
      consonantController: consonantController,
      horizontalVowelController: horizontalController,
      uiService: uiService,
      audioSelection: audioSelection,
      syllableLoader: syllableLoader,
      consonantLoader: _FakeConsonantYamlLoader(),
      vowelLoader: vowelLoader,
    );

    await verticalController.load();
    await horizontalController.load();

    expect(presenter.verticalVowelActive, isTrue);
    expect(presenter.horizontalVowelActive, isFalse);
    expect(presenter.verticalVowelGlyph, 'v1');
    expect(presenter.horizontalVowelGlyph, 'h1');

    presenter.onNextStage1();
    expect(presenter.verticalVowelActive, isTrue);
    expect(presenter.verticalVowelGlyph, 'v2');

    presenter.onNextStage1();
    expect(presenter.verticalVowelActive, isFalse);
    expect(presenter.horizontalVowelActive, isTrue);
    expect(presenter.horizontalVowelGlyph, 'h1');

    presenter.onNextStage1();
    expect(presenter.horizontalVowelActive, isTrue);
    expect(presenter.horizontalVowelGlyph, 'h2');

    presenter.onNextStage1();
    expect(presenter.verticalVowelActive, isTrue);
    expect(presenter.horizontalVowelActive, isFalse);
    expect(presenter.verticalVowelGlyph, 'v1');
  });

  test('Stage 1 previous switches panels and lands on last vowel', () async {
    final syllableLoader = _FakeSyllableYamlLoader(
      SyllableCatalog({
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'D',
      }),
    );
    final vowelLoader = _FakeVowelYamlLoader(
      vertical: ['v1', 'v2'],
      horizontal: ['h1', 'h2'],
    );
    final verticalController =
        VerticalVowelController(loader: vowelLoader, teachingStage: 1);
    final horizontalController = HorizontalVowelController(
      loader: vowelLoader,
      teachingStage: 1,
    );
    final consonantController =
        ConsonantController(loader: _FakeConsonantYamlLoader());
    final audioSelection = AudioSelection(
      selectedWpm: 120,
      fallbackWpm: AudioConstants.preferredWpm,
    );
    final playController = PlayController(
      loader: const SyllableYamlLoader(),
      audioPlayer: AudioAssetPlayer(),
      cacheStore: AudioCacheStore(),
      ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
      ttsService: TtsService(),
      selection: audioSelection,
    );
    final playEffects = PlayEffects(playController: playController);
    final uiService = HangulUIService(
      verticalVowelController: verticalController,
      consonantController: consonantController,
      horizontalVowelController: horizontalController,
      playEffects: playEffects,
    );
    final presenter = HangulPresenter(
      verticalVowelController: verticalController,
      consonantController: consonantController,
      horizontalVowelController: horizontalController,
      uiService: uiService,
      audioSelection: audioSelection,
      syllableLoader: syllableLoader,
      consonantLoader: _FakeConsonantYamlLoader(),
      vowelLoader: vowelLoader,
    );

    await verticalController.load();
    await horizontalController.load();

    presenter.onPreviousStage1();
    expect(presenter.verticalVowelActive, isFalse);
    expect(presenter.horizontalVowelActive, isTrue);
    expect(presenter.horizontalVowelGlyph, 'h2');

    presenter.onPreviousStage1();
    expect(presenter.horizontalVowelActive, isTrue);
    expect(presenter.horizontalVowelGlyph, 'h1');

    presenter.onPreviousStage1();
    expect(presenter.verticalVowelActive, isTrue);
    expect(presenter.horizontalVowelActive, isFalse);
    expect(presenter.verticalVowelGlyph, 'v2');
  });
}
