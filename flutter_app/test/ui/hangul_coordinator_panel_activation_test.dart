import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:hangul_02/ui/controllers/anchor_toggle_controller.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/control_scope_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/panel_activation_controller.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/ui/controllers/play_flow_controller.dart';
import 'package:hangul_02/ui/controllers/pronunciation_hint_controller.dart';
import 'package:hangul_02/ui/controllers/stage_flow_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/coordinators/hangul_coordinator.dart';
import 'package:hangul_02/ui/coordinators/hangul_state_coordinator.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/services/hangul_glyph_service.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';
import 'package:hangul_02/infra/settings_store.dart';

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
    return loadVowelsByTeachingStagesAndOrientation(
        [teachingStage], orientation);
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

class _FakeSettingsStore extends SettingsStore {
  @override
  Future<void> saveControlScope(String scope) async {}

  @override
  Future<void> saveStageIndex(int stageIndex) async {}

  @override
  Future<void> saveLeadingAnchorSelected(bool selected) async {}

  @override
  Future<void> saveVerticalVowelAnchorSelected(bool selected) async {}

  @override
  Future<void> saveHorizontalVowelAnchorSelected(bool selected) async {}

  @override
  Future<void> saveTerminatingAnchorSelected(bool selected) async {}

  @override
  Future<void> saveIncludeSpecialSyllables(bool include) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HangulCoordinator reacts to panel activation changes', () async {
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
    final stateCoordinator = HangulStateCoordinator(
      stageFlow: stageFlow,
      consonantController: consonantController,
      verticalVowelController: verticalController,
      horizontalVowelController: horizontalController,
      pronunciationHintController: hintController,
      glyphService: glyphService,
      onGlyphUpdated: (_) {},
      onStateUpdated: () {},
    );
    final playFlow = PlayFlowController(
      stageFlow: stageFlow,
      uiService: uiService,
    );
    final anchorToggleController = AnchorToggleController(
      settingsStore: _FakeSettingsStore(),
    );
    final controlScopeController = ControlScopeController(
      settingsStore: _FakeSettingsStore(),
      anchorToggleController: anchorToggleController,
      onScopeReset: stageFlow.resetForControlScopeChange,
    );
    final panelActivationController = PanelActivationController();

    var notifyCount = 0;
    final coordinator = HangulCoordinator.presenter(
      consonantController: consonantController,
      verticalVowelController: verticalController,
      horizontalVowelController: horizontalController,
      anchorToggleController: anchorToggleController,
      controlScopeController: controlScopeController,
      stageFlowController: stageFlow,
      pronunciationHintController: hintController,
      stateCoordinator: stateCoordinator,
      playFlowController: playFlow,
      panelActivationController: panelActivationController,
      onAnyChange: () => notifyCount++,
    );

    await consonantController.load();
    await verticalController.load();
    await horizontalController.load();

    coordinator.bind();
    panelActivationController.setLeadingActive(false);
    await Future<void>.delayed(Duration.zero);

    expect(notifyCount, greaterThan(0));
    coordinator.unbind();
  });
}
