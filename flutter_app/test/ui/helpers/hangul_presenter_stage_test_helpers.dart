import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';

import 'hangul_presenter_stage_harness.dart';

Future<void> settleStageTransition() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

Future<void> advanceStage(HangulPresenterStageHarness harness) async {
  harness.presenter.onNextStage();
  await settleStageTransition();
}

Future<void> advanceStages(
    HangulPresenterStageHarness harness, int count) async {
  for (var i = 0; i < count; i++) {
    await advanceStage(harness);
  }
}

HangulPresenterStageHarness buildFullStageHarness({
  required Map<String, String> catalogEntries,
}) {
  return HangulPresenterStageHarness(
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
    catalogEntries: catalogEntries,
  );
}

Map<String, String> fullStageCatalogWithStem(String stem) {
  return {
    SyllableCatalog.keyOf('ㄱ', 'v1'): '${stem}A',
    SyllableCatalog.keyOf('ㄱ', 'h1'): '${stem}B',
    SyllableCatalog.keyOf('ㄱ', 'v2'): '${stem}C',
    SyllableCatalog.keyOf('ㄱ', 'h2'): '${stem}D',
    SyllableCatalog.keyOf('ㄱ', 'vb'): '${stem}E',
    SyllableCatalog.keyOf('ㄱ', 'vy1'): '${stem}F',
    SyllableCatalog.keyOf('ㄱ', 'hy1'): '${stem}G',
    SyllableCatalog.keyOf('ㄱ', 'vy2'): '${stem}H',
    SyllableCatalog.keyOf('ㄱ', 'hy2'): '${stem}I',
    SyllableCatalog.keyOf('ㄱ', 'vw1'): '${stem}J',
    SyllableCatalog.keyOf('ㄱ', 'hw1'): '${stem}K',
    SyllableCatalog.keyOf('ㄱ', 'vw2'): '${stem}L',
    SyllableCatalog.keyOf('ㄱ', 'hw2'): '${stem}M',
  };
}
