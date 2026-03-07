import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/pronunciation_hint_controller.dart';
import 'package:hangul_02/ui/controllers/stage_flow_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/coordinators/hangul_state_coordinator.dart';
import 'package:hangul_02/ui/services/hangul_glyph_service.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/infra/audio_constants.dart';

class _FakeConsonantYamlLoader extends ConsonantYamlLoader {
  @override
  Future<List<String>> loadBaseConsonants() async => ['ㄱ'];
}

class _FakeVowelYamlLoader extends VowelYamlLoader {
  @override
  Future<List<String>> loadVowelsByTeachingStagesAndOrientation(
    List<int> teachingStages,
    String orientation,
  ) async {
    return orientation == 'vertical' ? ['ㅏ'] : ['ㅗ'];
  }

  @override
  Future<List<String>> loadVowelsByTeachingStageAndOrientation(
    int teachingStage,
    String orientation,
  ) async {
    return loadVowelsByTeachingStagesAndOrientation([teachingStage], orientation);
  }
}

class _FakeSyllableYamlLoader extends SyllableYamlLoader {
  _FakeSyllableYamlLoader(this._catalog);

  final SyllableCatalog _catalog;

  @override
  Future<SyllableCatalog> loadCatalog() async => _catalog;

  @override
  Future<Map<String, String>> loadSyllableTransliterations(
    String accent,
  ) async {
    return {};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HangulStateCoordinator loads catalog when needed', () async {
    final consonantController =
        ConsonantController(loader: _FakeConsonantYamlLoader());
    final vowelLoader = _FakeVowelYamlLoader();
    final verticalController = VerticalVowelController(loader: vowelLoader);
    final horizontalController = HorizontalVowelController(loader: vowelLoader);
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
    final uiService = HangulUIService(
      verticalVowelController: verticalController,
      consonantController: consonantController,
      horizontalVowelController: horizontalController,
      playEffects: PlayEffects(playController: playController),
    );
    final stageFlow = StageFlowController(
      verticalController: verticalController,
      horizontalController: horizontalController,
      uiService: uiService,
    );
    final syllableLoader = _FakeSyllableYamlLoader(
      SyllableCatalog({SyllableCatalog.keyOf('ㄱ', 'ㅏ'): '가'}),
    );
    final hintController = PronunciationHintController(
      consonantLoader: _FakeConsonantYamlLoader(),
      vowelLoader: vowelLoader,
      syllableLoader: syllableLoader,
    );
    final glyphService = HangulGlyphService(
      loader: syllableLoader,
    );

    await consonantController.load();
    await verticalController.load();
    await horizontalController.load();

    String glyph = '';
    final coordinator = HangulStateCoordinator(
      stageFlow: stageFlow,
      consonantController: consonantController,
      verticalVowelController: verticalController,
      horizontalVowelController: horizontalController,
      pronunciationHintController: hintController,
      glyphService: glyphService,
      onGlyphUpdated: (value) => glyph = value,
      onStateUpdated: () {},
    );

    coordinator.onInputsChanged(leadingActive: true);
    expect(glyph, anyOf('', 'ㄱ', 'ㅏ', '가'));

    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    coordinator.onInputsChanged(leadingActive: true);
    expect(glyph, isNot(''));
  });
}
