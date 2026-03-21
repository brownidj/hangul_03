import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/ui/hangul_panels_layout.dart';

import 'helpers/hangul_presenter_stage_harness.dart';

const String _leadingAnchorTooltip =
    'When this icon is black, you can advance or retreat the leading consonants '
    'and the vowels will play in sequence.';
const String _vowelAnchorTooltip =
    'When this icon is black, you can advance or retreat the vowels and the '
    'leading consonants will play in sequence.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Leading anchor shows long-press tooltip', (tester) async {
    final harness = HangulPresenterStageHarness(
      vertical: const ['ㅏ'],
      horizontal: const ['ㅗ'],
      catalogEntries: const {'ㄱㅏ': '가'},
    );
    await harness.loadControllers();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HangulPanelsLayout(presenter: harness.presenter),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final anchors = find.byIcon(Icons.anchor);
    expect(anchors, findsNWidgets(3));

    await tester.longPress(anchors.first);
    await tester.pumpAndSettle();

    expect(find.text(_leadingAnchorTooltip), findsOneWidget);
  });

  testWidgets('Vowel anchor shows long-press tooltip', (tester) async {
    final harness = HangulPresenterStageHarness(
      vertical: const ['ㅏ'],
      horizontal: const ['ㅗ'],
      catalogEntries: const {'ㄱㅏ': '가'},
    );
    await harness.loadControllers();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HangulPanelsLayout(presenter: harness.presenter),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final anchors = find.byIcon(Icons.anchor);
    expect(anchors, findsNWidgets(3));

    await tester.longPress(anchors.last);
    await tester.pumpAndSettle();

    expect(find.text(_vowelAnchorTooltip), findsOneWidget);
  });
}
