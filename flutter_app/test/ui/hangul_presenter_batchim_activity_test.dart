import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';

import 'helpers/hangul_presenter_stage_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Batchim activity mode supports A/B/C exercise flows', () async {
    final harness = buildFullStageHarness(
      catalogEntries: {
        ...fullStageCatalogWithStem(''),
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    await advanceStages(harness, 8);

    expect(harness.presenter.stageName, '9) Batchim basics (1)');
    expect(
      harness.presenter.batchimActivityMode,
      BatchimActivityMode.exerciseA,
    );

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
    final harness = buildFullStageHarness(
      catalogEntries: {
        ...fullStageCatalogWithStem(''),
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    await advanceStages(harness, 8);

    harness.presenter.setBatchimActivityMode(BatchimActivityMode.exerciseB);
    expect(
      harness.presenter.batchimActivityMode,
      BatchimActivityMode.exerciseB,
    );

    harness.presenter.onPreviousStage();
    await settleStageTransition();

    expect(harness.presenter.batchimActivityMode, BatchimActivityMode.learn);
  });
}
