import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';

import 'helpers/hangul_presenter_stage_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Changing consonant resets stage navigation and play state', () async {
    final harness = HangulPresenterStageHarness(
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
    final harness = HangulPresenterStageHarness(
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

  test('Stage 3 includes brightened vowels and remains playable', () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1'],
      horizontal: ['h1'],
      verticalStage2: ['v2'],
      horizontalStage2: ['h2'],
      stage3Vertical: ['vb'],
      stage3Horizontal: const [],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'vb'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'D',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'E',
      },
    );

    await harness.loadControllers();
    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(harness.presenter.stageName, 'Brightened vowels');
    expect(harness.verticalController.vowels, ['v1', 'v2', 'vb']);
    expect(harness.horizontalController.vowels, ['h1', 'h2']);

    harness.presenter.setLeadingActive(true);
    harness.presenter.onPlayTapped();
    expect(harness.presenter.playHasBeenClicked, isTrue);
  });

  test('Stage 4 includes aspirated consonants in cycle', () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1'],
      horizontal: ['h1'],
      verticalStage2: ['v2'],
      horizontalStage2: ['h2'],
      stage3Vertical: ['vb'],
      stage3Horizontal: const [],
      baseConsonants: ['ㄱ', 'ㄴ'],
      aspiratedConsonants: ['ㅋ', 'ㅌ', 'ㅍ'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㅋ', 'v1'): 'B',
        SyllableCatalog.keyOf('ㅌ', 'v1'): 'C',
        SyllableCatalog.keyOf('ㅍ', 'v1'): 'D',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'E',
        SyllableCatalog.keyOf('ㄱ', 'vb'): 'F',
      },
    );

    await harness.loadControllers();
    expect(harness.presenter.consonantGlyph, 'ㄱ');

    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(harness.presenter.stageName, 'More base consonants');
    expect(harness.presenter.consonantGlyph, 'ㄱ');

    harness.presenter.onNextConsonant();
    expect(harness.presenter.consonantGlyph, 'ㄴ');
    harness.presenter.onNextConsonant();
    expect(harness.presenter.consonantGlyph, 'ㅋ');
    harness.presenter.onNextConsonant();
    expect(harness.presenter.consonantGlyph, 'ㅌ');
    harness.presenter.onNextConsonant();
    expect(harness.presenter.consonantGlyph, 'ㅍ');
  });
}
