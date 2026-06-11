import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/settings_store.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';

class FakeConsonantYamlLoader extends ConsonantYamlLoader {
  FakeConsonantYamlLoader({
    this.baseConsonants = const ['ㄱ', 'ㄴ'],
    this.aspiratedConsonants = const ['ㅋ', 'ㅌ', 'ㅍ'],
  });

  final List<String> baseConsonants;
  final List<String> aspiratedConsonants;

  @override
  Future<List<String>> loadBaseConsonants() async {
    return baseConsonants;
  }

  @override
  Future<List<String>> loadConsonantsForTeachingStages(
    List<String> teachingStages,
  ) async {
    final bool includeBase = teachingStages.contains('base');
    final bool includeAspirated = teachingStages.contains('aspirated');
    return [
      if (includeBase) ...baseConsonants,
      if (includeAspirated) ...aspiratedConsonants,
    ];
  }

  @override
  Future<Map<String, String>> loadConsonantPronunciations(
    String accent,
  ) async {
    return {'ㄱ': "as in the k of 'ski' (no puff of air)"};
  }
}

class FakeSettingsStore extends SettingsStore {
  @override
  Future<void> saveAccent(String accent) async {}

  @override
  Future<void> saveWpm(int wpm) async {}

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

class FakeSyllableYamlLoader extends SyllableYamlLoader {
  FakeSyllableYamlLoader(this.catalog);

  final SyllableCatalog catalog;

  @override
  Future<SyllableCatalog> loadCatalog() async {
    return catalog;
  }

  @override
  Future<SyllableCatalog> loadCatalogWithTags(Set<String> includeTags) async {
    return catalog;
  }
}

class FakeVowelYamlLoader extends VowelYamlLoader {
  FakeVowelYamlLoader({
    required this.vertical,
    required this.horizontal,
    List<String>? verticalStage2,
    List<String>? horizontalStage2,
    List<String>? stage3Vertical,
    List<String>? stage3Horizontal,
    List<String>? stage5Vertical,
    List<String>? stage5Horizontal,
    List<String>? stage6Vertical,
    List<String>? stage6Horizontal,
    List<String>? stage7Vertical,
    List<String>? stage7Horizontal,
    List<String>? stage8Vertical,
    List<String>? stage8Horizontal,
  })  : _verticalStage2 = verticalStage2 ?? const [],
        _horizontalStage2 = horizontalStage2 ?? const [],
        _stage3Vertical = stage3Vertical ?? const [],
        _stage3Horizontal = stage3Horizontal ?? const [],
        _stage5Vertical = stage5Vertical ?? const [],
        _stage5Horizontal = stage5Horizontal ?? const [],
        _stage6Vertical = stage6Vertical ?? const [],
        _stage6Horizontal = stage6Horizontal ?? const [],
        _stage7Vertical = stage7Vertical ?? const [],
        _stage7Horizontal = stage7Horizontal ?? const [],
        _stage8Vertical = stage8Vertical ?? const [],
        _stage8Horizontal = stage8Horizontal ?? const [];

  final List<String> vertical;
  final List<String> horizontal;
  final List<String> _verticalStage2;
  final List<String> _horizontalStage2;
  final List<String> _stage3Vertical;
  final List<String> _stage3Horizontal;
  final List<String> _stage5Vertical;
  final List<String> _stage5Horizontal;
  final List<String> _stage6Vertical;
  final List<String> _stage6Horizontal;
  final List<String> _stage7Vertical;
  final List<String> _stage7Horizontal;
  final List<String> _stage8Vertical;
  final List<String> _stage8Horizontal;

  @override
  Future<List<String>> loadVowelsByTeachingStagesAndOrientation(
    List<int> teachingStages,
    String orientation,
  ) async {
    final bool includesStage1 = teachingStages.contains(1);
    final bool includesStage2 = teachingStages.contains(2);
    final bool includesStage3 = teachingStages.contains(3);
    final bool includesStage5 = teachingStages.contains(5);
    final bool includesStage6 = teachingStages.contains(6);
    final bool includesStage7 = teachingStages.contains(7);
    final bool includesStage8 = teachingStages.contains(8);
    final List<String> stage1 =
        orientation == 'vertical' ? vertical : horizontal;
    final List<String> stage2 =
        orientation == 'vertical' ? _verticalStage2 : _horizontalStage2;
    final List<String> stage3 =
        orientation == 'vertical' ? _stage3Vertical : _stage3Horizontal;
    final List<String> stage5 =
        orientation == 'vertical' ? _stage5Vertical : _stage5Horizontal;
    final List<String> stage6 =
        orientation == 'vertical' ? _stage6Vertical : _stage6Horizontal;
    final List<String> stage7 =
        orientation == 'vertical' ? _stage7Vertical : _stage7Horizontal;
    final List<String> stage8 =
        orientation == 'vertical' ? _stage8Vertical : _stage8Horizontal;
    final List<String> combined = [
      if (includesStage1) ...stage1,
      if (includesStage2) ...stage2,
      if (includesStage3) ...stage3,
      if (includesStage5) ...stage5,
      if (includesStage6) ...stage6,
      if (includesStage7) ...stage7,
      if (includesStage8) ...stage8,
    ];
    if (combined.isNotEmpty) {
      return combined;
    }
    if (orientation == 'vertical') {
      return includesStage2 ? [...vertical, ..._verticalStage2] : vertical;
    }
    return includesStage2 ? [...horizontal, ..._horizontalStage2] : horizontal;
  }

  @override
  Future<List<String>> loadVowelsByTeachingStageAndOrientation(
    int teachingStage,
    String orientation,
  ) async {
    return loadVowelsByTeachingStagesAndOrientation(
      [teachingStage],
      orientation,
    );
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

class HangulPresenterStageHarness {
  HangulPresenterStageHarness({
    required List<String> vertical,
    required List<String> horizontal,
    List<String>? verticalStage2,
    List<String>? horizontalStage2,
    List<String>? stage3Vertical,
    List<String>? stage3Horizontal,
    List<String>? stage5Vertical,
    List<String>? stage5Horizontal,
    List<String>? stage6Vertical,
    List<String>? stage6Horizontal,
    List<String>? stage7Vertical,
    List<String>? stage7Horizontal,
    List<String>? stage8Vertical,
    List<String>? stage8Horizontal,
    List<String>? baseConsonants,
    List<String>? aspiratedConsonants,
    required Map<String, String> catalogEntries,
  })  : vowelLoader = FakeVowelYamlLoader(
          vertical: vertical,
          horizontal: horizontal,
          verticalStage2: verticalStage2,
          horizontalStage2: horizontalStage2,
          stage3Vertical: stage3Vertical,
          stage3Horizontal: stage3Horizontal,
          stage5Vertical: stage5Vertical,
          stage5Horizontal: stage5Horizontal,
          stage6Vertical: stage6Vertical,
          stage6Horizontal: stage6Horizontal,
          stage7Vertical: stage7Vertical,
          stage7Horizontal: stage7Horizontal,
          stage8Vertical: stage8Vertical,
          stage8Horizontal: stage8Horizontal,
        ),
        consonantLoader = FakeConsonantYamlLoader(
          baseConsonants: baseConsonants ?? const ['ㄱ', 'ㄴ'],
          aspiratedConsonants: aspiratedConsonants ?? const ['ㅋ', 'ㅌ', 'ㅍ'],
        ),
        syllableLoader =
            FakeSyllableYamlLoader(SyllableCatalog(catalogEntries));

  final FakeVowelYamlLoader vowelLoader;
  final FakeConsonantYamlLoader consonantLoader;
  final FakeSyllableYamlLoader syllableLoader;
  late final VerticalVowelController verticalController =
      VerticalVowelController(loader: vowelLoader, teachingStage: 1);
  late final HorizontalVowelController horizontalController =
      HorizontalVowelController(loader: vowelLoader, teachingStage: 1);
  late final ConsonantController consonantController =
      ConsonantController(loader: consonantLoader);
  late final AudioSelection audioSelection = AudioSelection(
    selectedWpm: 120,
    fallbackWpm: AudioConstants.preferredWpm,
  );
  late final PlayController playController = PlayController(
    loader: const SyllableYamlLoader(),
    audioPlayer: AudioAssetPlayer(),
    cacheStore: AudioCacheStore(),
    ttsClient: TtsBackendClient(endpoint: 'http://localhost/tts'),
    ttsService: TtsService(),
    selection: audioSelection,
  );
  late final PlayEffects playEffects =
      PlayEffects(playController: playController);
  late final HangulUIService uiService = HangulUIService(
    verticalVowelController: verticalController,
    consonantController: consonantController,
    horizontalVowelController: horizontalController,
    playEffects: playEffects,
  );
  late final HangulPresenter presenter = HangulPresenter(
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

  Future<void> loadControllers({int consonantLoads = 1}) async {
    presenter;
    await verticalController.load();
    await horizontalController.load();
    for (var i = 0; i < consonantLoads; i++) {
      await consonantController.load();
    }
  }
}
