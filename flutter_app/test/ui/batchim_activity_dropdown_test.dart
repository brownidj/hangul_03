import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/syllable_catalog.dart';
import 'package:hangul_02/ui/batchim_exercises_screen.dart';
import 'package:hangul_02/ui/hangul_panels_layout.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';
import 'package:hangul_02/ui/stage_app_bar_actions.dart';

import 'helpers/hangul_presenter_stage_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Exercise dropdown selection updates presenter mode',
      (tester) async {
    final harness = buildFullStageHarness(
      catalogEntries: {
        ...fullStageCatalogWithStem(''),
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    harness.presenter.onSelectStage(8);
    await tester.pump(const Duration(milliseconds: 50));

    expect(harness.presenter.isBatchimStage, isTrue);
    expect(
      harness.presenter.batchimActivityMode,
      BatchimActivityMode.exerciseA,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: harness.presenter,
            builder: (context, _) => Column(
              children: [
                BatchimActivityDropdown(presenter: harness.presenter),
                Text(
                  harness.presenter.batchimActivityLabel(
                    harness.presenter.batchimActivityMode,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('B: 7 endings').last);
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      harness.presenter.batchimActivityMode,
      BatchimActivityMode.exerciseB,
    );
    expect(find.text('B: 7 endings'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Temporary Open Exercises button navigates to exercises screen',
      (tester) async {
    final harness = buildFullStageHarness(
      catalogEntries: {
        ...fullStageCatalogWithStem(''),
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    harness.presenter.onSelectStage(8);
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HangulPanelsLayout(presenter: harness.presenter),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Exercises'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Exercises'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(BatchimExercisesScreen), findsOneWidget);
    expect(
      find.text(
        'Do these all end with the same clipped t-like stop ([t̚])?',
      ),
      findsOneWidget,
    );
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('Exercises button is hidden outside batchim stages',
      (tester) async {
    final harness = buildFullStageHarness(
      catalogEntries: {
        ...fullStageCatalogWithStem(''),
        SyllableCatalog.keyOf('ㄱ', 'v1'): '가',
        SyllableCatalog.keyOf('ㄱ', 'h1'): '고',
      },
    );
    await harness.loadControllers();
    expect(harness.presenter.isBatchimStage, isFalse);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HangulPanelsLayout(presenter: harness.presenter),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Exercises'), findsNothing);
  });
}
