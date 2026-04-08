import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';

import 'helpers/hangul_presenter_stage_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> advanceStage(HangulPresenterStageHarness harness) async {
    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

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

    expect(harness.presenter.stageName, "1) Let's start!");
    expect(harness.verticalController.vowels, ['v1']);
    expect(harness.horizontalController.vowels, ['h1']);

    harness.presenter.onNextStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(harness.presenter.stageName, '2) More stems');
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

    expect(harness.presenter.stageName, '3) Brightened vowels');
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
        SyllableCatalog.keyOf('ㄴ', 'v1'): 'A2',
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

    expect(harness.presenter.stageName, '4) More base consonants');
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

  test('Stages progress through stage 10 with batchim basics wired', () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1'],
      horizontal: ['h1'],
      verticalStage2: ['v2'],
      horizontalStage2: ['h2'],
      stage3Vertical: ['vb'],
      stage3Horizontal: const [],
      stage5Vertical: ['vy1'],
      stage5Horizontal: ['hy1'],
      stage6Vertical: ['vy2'],
      stage6Horizontal: ['hy2'],
      stage7Vertical: ['vw1'],
      stage7Horizontal: ['hw1'],
      stage8Vertical: ['vw2'],
      stage8Horizontal: ['hw2'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): 'A',
        SyllableCatalog.keyOf('ㄱ', 'h1'): 'B',
        SyllableCatalog.keyOf('ㄱ', 'v2'): 'C',
        SyllableCatalog.keyOf('ㄱ', 'h2'): 'D',
        SyllableCatalog.keyOf('ㄱ', 'vb'): 'E',
        SyllableCatalog.keyOf('ㄱ', 'vy1'): 'F',
        SyllableCatalog.keyOf('ㄱ', 'hy1'): 'G',
        SyllableCatalog.keyOf('ㄱ', 'vy2'): 'H',
        SyllableCatalog.keyOf('ㄱ', 'hy2'): 'I',
        SyllableCatalog.keyOf('ㄱ', 'vw1'): 'J',
        SyllableCatalog.keyOf('ㄱ', 'hw1'): 'K',
        SyllableCatalog.keyOf('ㄱ', 'vw2'): 'L',
        SyllableCatalog.keyOf('ㄱ', 'hw2'): 'M',
      },
    );

    await harness.loadControllers();

    expect(harness.presenter.stageName, "1) Let's start!");
    expect(harness.presenter.stagePreviousEnabled, isFalse);
    expect(harness.presenter.stageNextEnabled, isTrue);
    expect(harness.verticalController.vowels, ['v1']);
    expect(harness.horizontalController.vowels, ['h1']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '2) More stems');
    expect(harness.verticalController.vowels, ['v1', 'v2']);
    expect(harness.horizontalController.vowels, ['h1', 'h2']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '3) Brightened vowels');
    expect(harness.verticalController.vowels, ['v1', 'v2', 'vb']);
    expect(harness.horizontalController.vowels, ['h1', 'h2']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '4) More base consonants');
    expect(harness.verticalController.vowels, ['v1', 'v2', 'vb']);
    expect(harness.horizontalController.vowels, ['h1', 'h2']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '5) Y-vowels (1)');
    expect(harness.verticalController.vowels, ['v1', 'v2', 'vb', 'vy1']);
    expect(harness.horizontalController.vowels, ['h1', 'h2', 'hy1']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '6) Y-vowels (2)');
    expect(harness.verticalController.vowels, ['v1', 'v2', 'vb', 'vy1', 'vy2']);
    expect(harness.horizontalController.vowels, ['h1', 'h2', 'hy1', 'hy2']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '7) W-compounds (1)');
    expect(harness.verticalController.vowels,
        ['v1', 'v2', 'vb', 'vy1', 'vy2', 'vw1']);
    expect(
        harness.horizontalController.vowels, ['h1', 'h2', 'hy1', 'hy2', 'hw1']);

    await advanceStage(harness);
    expect(harness.presenter.stageName, '8) W-compounds (2)');
    expect(harness.presenter.stagePreviousEnabled, isTrue);
    expect(harness.presenter.stageNextEnabled, isTrue);
    expect(
      harness.verticalController.vowels,
      ['v1', 'v2', 'vb', 'vy1', 'vy2', 'vw1', 'vw2'],
    );
    expect(
      harness.horizontalController.vowels,
      ['h1', 'h2', 'hy1', 'hy2', 'hw1', 'hw2'],
    );

    await advanceStage(harness);
    expect(harness.presenter.stageName, '9) Batchim basics (1)');
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(harness.presenter.stagePreviousEnabled, isTrue);
    expect(harness.presenter.stageNextEnabled, isTrue);
    expect(harness.presenter.terminatingActive, isTrue);
    expect(harness.presenter.terminatingConsonantGlyph, isNotEmpty);
    expect(harness.presenter.leadingAnchorEnabled, isFalse);
    expect(harness.presenter.leadingAnchorSelected, isFalse);
    expect(harness.presenter.terminatingAnchorSelected, isTrue);
    expect(
      harness.verticalController.vowels,
      ['v1', 'v2', 'vb', 'vy1', 'vy2', 'vw1', 'vw2'],
    );
    expect(
      harness.horizontalController.vowels,
      ['h1', 'h2', 'hy1', 'hy2', 'hw1', 'hw2'],
    );

    await advanceStage(harness);
    expect(harness.presenter.stageName, '10) Batchim basics (2)');
    expect(harness.presenter.stagePreviousEnabled, isTrue);
    expect(harness.presenter.stageNextEnabled, isFalse);
    expect(harness.presenter.terminatingActive, isTrue);
    expect(harness.presenter.leadingAnchorEnabled, isTrue);
    expect(harness.presenter.leadingAnchorSelected, isTrue);
    expect(harness.presenter.terminatingAnchorSelected, isTrue);
    expect(harness.presenter.verticalVowelAnchorSelected, isFalse);
    expect(harness.presenter.horizontalVowelAnchorSelected, isFalse);
    expect(
      harness.verticalController.vowels,
      ['v1', 'v2', 'vb', 'vy1', 'vy2', 'vw1', 'vw2'],
    );
    expect(
      harness.horizontalController.vowels,
      ['h1', 'h2', 'hy1', 'hy2', 'hw1', 'hw2'],
    );
  });

  test('Batchim activity mode supports A/B/C exercise flows', () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1'],
      horizontal: ['h1'],
      verticalStage2: ['v2'],
      horizontalStage2: ['h2'],
      stage3Vertical: ['vb'],
      stage3Horizontal: const [],
      stage5Vertical: ['vy1'],
      stage5Horizontal: ['hy1'],
      stage6Vertical: ['vy2'],
      stage6Horizontal: ['hy2'],
      stage7Vertical: ['vw1'],
      stage7Horizontal: ['hw1'],
      stage8Vertical: ['vw2'],
      stage8Horizontal: ['hw2'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    for (var i = 0; i < 8; i++) {
      await advanceStage(harness);
    }

    expect(harness.presenter.stageName, '9) Batchim basics (1)');
    expect(
        harness.presenter.batchimActivityMode, BatchimActivityMode.exerciseA);

    harness.presenter.setBatchimActivityMode(BatchimActivityMode.exerciseA);
    expect(harness.presenter.exerciseCount, greaterThan(0));
    harness.presenter.submitExerciseAAnswer(true);
    expect(harness.presenter.exerciseFeedback, isNotEmpty);

    harness.presenter.setBatchimActivityMode(BatchimActivityMode.exerciseB);
    harness.presenter.submitExerciseBAnswer('ㄱ');
    expect(harness.presenter.exerciseFeedback, isNotEmpty);

    harness.presenter.setBatchimActivityMode(BatchimActivityMode.exerciseC);
    harness.presenter.submitExerciseCAnswer(0);
    expect(harness.presenter.exerciseFeedback, isNotEmpty);

    final int previousIndex = harness.presenter.exerciseIndex;
    harness.presenter.nextBatchimExerciseItem();
    expect(harness.presenter.exerciseIndex, isNot(previousIndex));
  });

  test('Changing stage resets batchim activity mode to Learn outside Batchim',
      () async {
    final harness = HangulPresenterStageHarness(
      vertical: ['v1'],
      horizontal: ['h1'],
      verticalStage2: ['v2'],
      horizontalStage2: ['h2'],
      stage3Vertical: ['vb'],
      stage3Horizontal: const [],
      stage5Vertical: ['vy1'],
      stage5Horizontal: ['hy1'],
      stage6Vertical: ['vy2'],
      stage6Horizontal: ['hy2'],
      stage7Vertical: ['vw1'],
      stage7Horizontal: ['hw1'],
      stage8Vertical: ['vw2'],
      stage8Horizontal: ['hw2'],
      catalogEntries: {
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    for (var i = 0; i < 8; i++) {
      await advanceStage(harness);
    }

    harness.presenter.setBatchimActivityMode(BatchimActivityMode.exerciseB);
    expect(
        harness.presenter.batchimActivityMode, BatchimActivityMode.exerciseB);

    harness.presenter.onPreviousStage();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(harness.presenter.batchimActivityMode, BatchimActivityMode.learn);
  });
}
