import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/accent.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/ui/controllers/final_consonant_controller.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';

import 'helpers/hangul_lesson_playback_alignment_harness.dart';
import 'helpers/hangul_presenter_stage_harness.dart';
import 'helpers/hangul_presenter_stage_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Skip-unavailable consonant step lands on valid glyph and plays it',
      () async {
    final vowelLoader = FakeVowelYamlLoader(
      vertical: const <String>['v1'],
      horizontal: const <String>['h1'],
    );
    final consonantLoader = FakeConsonantYamlLoader(
      baseConsonants: const <String>['ㄱ', 'ㄴ', 'ㅋ'],
      aspiratedConsonants: const <String>[],
    );
    final syllableLoader = FakeSyllableYamlLoader(
      SyllableCatalog(<String, String>{
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㅋ', 'v1'): '카',
      }),
    );
    final fixture = await buildCustomAlignmentFixture(
      vowelLoader: vowelLoader,
      consonantLoader: consonantLoader,
      syllableLoader: syllableLoader,
    );
    final presenter = fixture.presenter;
    final player = fixture.audioPlayer;

    presenter.applySettings(
      wpm: 120,
      accent: Accent.british,
      leadingAnchorSelected: false,
      verticalVowelAnchorSelected: true,
      horizontalVowelAnchorSelected: false,
      terminatingAnchorSelected: false,
    );
    expect(presenter.verticalVowelAnchorSelected, isTrue);

    final int beforeSeed = player.records.length;
    presenter.onPlayTapped();
    await waitForRecordCount(player, beforeSeed + 1);
    final int before = player.records.length;
    presenter.onNextConsonant();
    await waitForRecordCount(player, before + 1);

    expect(presenter.consonantGlyph, 'ㅋ');
    expect(presenter.hangulGlyph, '카');
    expect(player.records.last.glyph, '카');
    expect(
      player.records.last.resolvedPath,
      'audio/ko-KR-Wavenet-A/120/카.wav',
    );
  });

  test('Skip-unavailable final step lands on valid CVC glyph and plays it',
      () async {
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
      baseConsonants: const <String>['ㄱ'],
      aspiratedConsonants: const <String>[],
    );
    final syllableLoader = FakeSyllableYamlLoader(
      SyllableCatalog(<String, String>{
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'v1', finalConsonant: 'ㄴ'): '간',
      }),
    );
    final fixture = await buildCustomAlignmentFixture(
      vowelLoader: vowelLoader,
      consonantLoader: consonantLoader,
      syllableLoader: syllableLoader,
      finalConsonantController: FinalConsonantController(
        loader: FakeFinalYamlLoader(const <String>['ㄱ', 'ㄷ', 'ㄴ']),
      ),
    );
    final presenter = fixture.presenter;
    final player = fixture.audioPlayer;

    await selectStage(presenter, 8);
    await settleStageTransition();
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'v1');

    expect(presenter.terminatingConsonantGlyph, 'ㄴ');
    presenter.onNextTerminatingConsonant();
    await settleStageTransition();
    expect(presenter.terminatingConsonantGlyph, 'ㄴ');
    expect(presenter.hangulGlyph, '간');

    final int before = player.records.length;
    presenter.onPlayTapped();
    await waitForRecordCount(player, before + 1);
    expect(player.records.last.glyph, '간');
    expect(
      player.records.last.resolvedPath,
      'audio/ko-KR-Wavenet-A/120/간.wav',
    );
  });
}
