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
import 'package:hangul_02/infra/settings_store.dart';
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
    return ['ㄱ', 'ㄴ'];
  }

  @override
  Future<Map<String, String>> loadConsonantPronunciations(
    String accent,
  ) async {
    return {'ㄱ': "as in the k of 'ski' (no puff of air)"};
  }
}

class _FakeSettingsStore extends SettingsStore {
  @override
  Future<void> saveAccent(String accent) async {}

  @override
  Future<void> saveWpm(int wpm) async {}

  @override
  Future<void> saveControlScope(String scope) async {}

  @override
  Future<void> saveLeadingAnchorSelected(bool selected) async {}

  @override
  Future<void> saveVerticalVowelAnchorSelected(bool selected) async {}

  @override
  Future<void> saveHorizontalVowelAnchorSelected(bool selected) async {}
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
    List<String>? verticalStage2,
    List<String>? horizontalStage2,
  })  : _verticalStage2 = verticalStage2 ?? const [],
        _horizontalStage2 = horizontalStage2 ?? const [];

  final List<String> vertical;
  final List<String> horizontal;
  final List<String> _verticalStage2;
  final List<String> _horizontalStage2;

  @override
  Future<List<String>> loadVowelsByTeachingStagesAndOrientation(
    List<int> teachingStages,
    String orientation,
  ) async {
    final bool includesStage2 = teachingStages.contains(2);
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

class _Harness {
  _Harness({
    required List<String> vertical,
    required List<String> horizontal,
    List<String>? verticalStage2,
    List<String>? horizontalStage2,
    required Map<String, String> catalogEntries,
  })  : vowelLoader = _FakeVowelYamlLoader(
          vertical: vertical,
          horizontal: horizontal,
          verticalStage2: verticalStage2,
          horizontalStage2: horizontalStage2,
        ),
        syllableLoader =
            _FakeSyllableYamlLoader(SyllableCatalog(catalogEntries));

  final _FakeVowelYamlLoader vowelLoader;
  final _FakeSyllableYamlLoader syllableLoader;
  late final VerticalVowelController verticalController =
      VerticalVowelController(loader: vowelLoader, teachingStage: 1);
  late final HorizontalVowelController horizontalController =
      HorizontalVowelController(loader: vowelLoader, teachingStage: 1);
  late final ConsonantController consonantController =
      ConsonantController(loader: _FakeConsonantYamlLoader());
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
    consonantLoader: _FakeConsonantYamlLoader(),
    vowelLoader: vowelLoader,
    settingsStore: _FakeSettingsStore(),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stage 1 advances vertical then horizontal and loops', () async {
    final harness = _Harness(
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
    final harness = _Harness(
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

  test('Changing consonant resets stage navigation and play state', () async {
    final harness = _Harness(
      vertical: ['v1'],
      horizontal: ['h1'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
      },
    );

    await harness.loadControllers();

    harness.presenter.onPlayTapped();
    expect(harness.presenter.stage1NavEnabled, isTrue);
    expect(harness.presenter.playHasBeenClicked, isTrue);

    harness.presenter.onNextConsonant();
    expect(harness.presenter.stage1NavEnabled, isFalse);
    expect(harness.presenter.playHasBeenClicked, isFalse);
  });

  test('Stage 2 includes Stage 1 vowels', () async {
    final harness = _Harness(
      vertical: ['v1'],
      horizontal: ['h1'],
      verticalStage2: ['v2'],
      horizontalStage2: ['h2'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'D',
      },
    );

    await harness.loadControllers();

    expect(harness.presenter.stageName, "Let's start!");
    expect(harness.verticalController.vowels, ['v1']);
    expect(harness.horizontalController.vowels, ['h1']);

    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(harness.presenter.stageName, 'More stems');
    expect(harness.verticalController.vowels, ['v1', 'v2']);
    expect(harness.horizontalController.vowels, ['h1', 'h2']);
  });
}
