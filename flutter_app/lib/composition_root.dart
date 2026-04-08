import 'package:flutter/material.dart';

import 'domain/accent.dart';
import 'ui/control_scope.dart';
import 'infra/audio_asset_player.dart';
import 'infra/audio_cache_store.dart';
import 'infra/audio_constants.dart';
import 'infra/audio_debug_logger.dart';
import 'infra/consonant_yaml_loader.dart';
import 'domain/audio_selection.dart';
import 'infra/syllable_yaml_loader.dart';
import 'infra/settings_store.dart';
import 'infra/tts_backend_client.dart';
import 'infra/tts_service.dart';
import 'infra/vowel_yaml_loader.dart';
import 'ui/controllers/consonant_controller.dart';
import 'ui/controllers/horizontal_vowel_controller.dart';
import 'ui/controllers/play_controller.dart';
import 'ui/controllers/vertical_vowel_controller.dart';
import 'ui/coordinators/hangul_coordinator.dart';
import 'ui/effects/play_effects.dart';
import 'ui/hangul_screen.dart';
import 'ui/splash_screen.dart';
import 'ui/presenters/hangul_presenter.dart';
import 'ui/services/hangul_ui_service.dart';

class HangulApp extends StatefulWidget {
  const HangulApp({super.key});

  @override
  State<HangulApp> createState() => _HangulAppState();
}

class _HangulAppState extends State<HangulApp> {
  bool _showSplash = true;
  late final VerticalVowelController _verticalVowelController;
  late final ConsonantController _consonantController;
  late final HorizontalVowelController _horizontalVowelController;
  late final PlayController _playController;
  late final PlayEffects _playEffects;
  late final HangulUIService _hangulUIService;
  late final HangulPresenter _hangulPresenter;
  late final AudioSelection _audioSelection;
  late final HangulCoordinator _hangulCoordinator;
  late final ConsonantYamlLoader _consonantLoader;
  late final VowelYamlLoader _vowelLoader;
  late final SettingsStore _settingsStore;

  @override
  void initState() {
    super.initState();
    _settingsStore = SettingsStore();
    _consonantLoader = const ConsonantYamlLoader();
    _vowelLoader = const VowelYamlLoader();
    _verticalVowelController = VerticalVowelController(loader: _vowelLoader);
    _consonantController = ConsonantController(loader: _consonantLoader);
    _horizontalVowelController =
        HorizontalVowelController(loader: _vowelLoader);
    _audioSelection = AudioSelection(
      selectedWpm: 120,
      fallbackWpm: AudioConstants.preferredWpm,
    );
    _playController = PlayController(
      loader: const SyllableYamlLoader(),
      audioPlayer: AudioAssetPlayer(),
      cacheStore: AudioCacheStore(),
      ttsClient: TtsBackendClient(
        endpoint: 'https://us-central1-hangul-say-it.cloudfunctions.net/tts',
      ),
      ttsService: TtsService(),
      selection: _audioSelection,
      logger: const AudioDebugLogger(),
    );
    _playEffects = PlayEffects(playController: _playController);
    _hangulUIService = HangulUIService(
      verticalVowelController: _verticalVowelController,
      consonantController: _consonantController,
      horizontalVowelController: _horizontalVowelController,
      playEffects: _playEffects,
    );
    _hangulPresenter = HangulPresenter(
      verticalVowelController: _verticalVowelController,
      consonantController: _consonantController,
      horizontalVowelController: _horizontalVowelController,
      uiService: _hangulUIService,
      audioSelection: _audioSelection,
      syllableLoader: const SyllableYamlLoader(),
      consonantLoader: _consonantLoader,
      vowelLoader: _vowelLoader,
      settingsStore: _settingsStore,
    );
    _hangulCoordinator = HangulCoordinator.startup(
      verticalVowelController: _verticalVowelController,
      consonantController: _consonantController,
      playController: _playController,
    );
    _hangulCoordinator.start();
    _horizontalVowelController.load();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final accentKey = await _settingsStore.loadAccent();
    final wpm = await _settingsStore.loadWpm();
    final stageIndex = await _settingsStore.loadStageIndex();
    final controlScopeKey = await _settingsStore.loadControlScope();
    final leadingAnchorSelected =
        await _settingsStore.loadLeadingAnchorSelected();
    final verticalVowelAnchorSelected =
        await _settingsStore.loadVerticalVowelAnchorSelected();
    final horizontalVowelAnchorSelected =
        await _settingsStore.loadHorizontalVowelAnchorSelected();
    final terminatingAnchorSelected =
        await _settingsStore.loadTerminatingAnchorSelected();
    final includeSpecialSyllables =
        await _settingsStore.loadIncludeSpecialSyllables();
    final Accent accent = Accent.values.firstWhere(
      (value) => value.key == accentKey,
      orElse: () => Accent.british,
    );
    final ControlScope controlScope = ControlScope.values.firstWhere(
      (value) => value.name == controlScopeKey,
      orElse: () => ControlScope.consonant,
    );
    _hangulPresenter.applySettings(
      wpm: wpm ?? _audioSelection.selectedWpm,
      accent: accent,
      controlScope: controlScope,
      leadingAnchorSelected: leadingAnchorSelected ?? true,
      verticalVowelAnchorSelected: verticalVowelAnchorSelected ?? false,
      horizontalVowelAnchorSelected: horizontalVowelAnchorSelected ?? false,
      terminatingAnchorSelected: (stageIndex != null && stageIndex >= 8)
          ? (terminatingAnchorSelected ?? false)
          : false,
      includeSpecialSyllables: includeSpecialSyllables ?? false,
    );
    if (stageIndex != null) {
      _hangulPresenter.restoreStageIndex(stageIndex);
    }
  }

  @override
  void dispose() {
    _verticalVowelController.dispose();
    _consonantController.dispose();
    _horizontalVowelController.dispose();
    _playController.dispose();
    _hangulPresenter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hangul_02',
      debugShowCheckedModeBanner: false,
      home: _showSplash
          ? SplashScreen(
              onStart: () {
                setState(() {
                  _showSplash = false;
                });
              },
            )
          : HangulScreen(
              presenter: _hangulPresenter,
            ),
    );
  }
}
