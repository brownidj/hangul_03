import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/audio_selection.dart';
import 'package:hangul_02/infra/audio_constants.dart';
import 'package:hangul_02/infra/consonant_yaml_loader.dart';
import 'package:hangul_02/infra/settings_store.dart';
import 'package:hangul_02/infra/syllable_yaml_loader.dart';
import 'package:hangul_02/infra/vowel_yaml_loader.dart';
import 'package:hangul_02/ui/controllers/consonant_controller.dart';
import 'package:hangul_02/ui/controllers/horizontal_vowel_controller.dart';
import 'package:hangul_02/ui/controllers/vertical_vowel_controller.dart';
import 'package:hangul_02/ui/control_scope.dart';
import 'package:hangul_02/ui/hangul_controls_bar.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';
import 'package:hangul_02/ui/services/hangul_ui_service.dart';
import 'package:hangul_02/ui/effects/play_effects.dart';
import 'package:hangul_02/ui/controllers/play_controller.dart';
import 'package:hangul_02/infra/audio_asset_player.dart';
import 'package:hangul_02/infra/audio_cache_store.dart';
import 'package:hangul_02/infra/tts_backend_client.dart';
import 'package:hangul_02/infra/tts_service.dart';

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
    return const [];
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Controls bar defaults to vowel scope', (tester) async {
    final consonantLoader = _FakeConsonantYamlLoader();
    final vowelLoader = _FakeVowelYamlLoader();
    final verticalController = VerticalVowelController(loader: vowelLoader);
    final horizontalController = HorizontalVowelController(loader: vowelLoader);
    final consonantController = ConsonantController(loader: consonantLoader);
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
    final presenter = HangulPresenter(
      verticalVowelController: verticalController,
      consonantController: consonantController,
      horizontalVowelController: horizontalController,
      uiService: uiService,
      audioSelection: audioSelection,
      syllableLoader: const SyllableYamlLoader(),
      consonantLoader: consonantLoader,
      vowelLoader: vowelLoader,
      settingsStore: _FakeSettingsStore(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HangulControlsBar(presenter: presenter),
        ),
      ),
    );

    expect(find.byKey(const Key('controls_row')), findsOneWidget);
    expect(find.text('Consonants'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<ControlScope>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vowels').last);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HangulControlsBar(presenter: presenter),
        ),
      ),
    );

    expect(find.text('Vowels'), findsOneWidget);
  });
}
