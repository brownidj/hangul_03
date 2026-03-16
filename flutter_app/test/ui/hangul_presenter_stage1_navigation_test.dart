import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';

import 'helpers/hangul_presenter_stage_harness.dart';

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
}
