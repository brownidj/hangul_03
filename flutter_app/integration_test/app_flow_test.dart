import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:hangul_02/composition_root.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launches from splash and shows main learning controls',
      (tester) async {
    await tester.pumpWidget(const HangulApp());

    expect(find.text('Start'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();

    await _pumpUntilFound(
      tester,
      find.byKey(const Key('controls_row')),
      timeout: const Duration(seconds: 15),
    );

    expect(find.text('Play'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('navigates stages from app bar dropdown', (tester) async {
    await tester.pumpWidget(const HangulApp());
    await tester.tap(find.text('Start'));
    await tester.pump();

    await _pumpUntilFound(
      tester,
      find.byKey(const Key('controls_row')),
      timeout: const Duration(seconds: 15),
    );

    final Finder stageDropdown = find.byType(DropdownButton<int>);
    expect(stageDropdown, findsOneWidget);

    await _selectStage(tester, stageDropdown, "1) Let's start!");
    expect(_stageTitleStartingWith('1)'), findsOneWidget);

    await _selectStage(tester, stageDropdown, '2) More stems');
    expect(find.text('2) More stems'), findsOneWidget);

    await _selectStage(tester, stageDropdown, '3) Brightened vowels');
    expect(find.text('3) Brightened vowels'), findsOneWidget);

    final Finder playButton = find.widgetWithText(FilledButton, 'Play');
    expect(playButton, findsOneWidget);
    await tester.tap(playButton);
    await tester.pumpAndSettle();

    await _selectStage(tester, stageDropdown, '2) More stems');
    expect(find.text('2) More stems'), findsOneWidget);
  });
}

Future<void> _selectStage(
  WidgetTester tester,
  Finder stageDropdown,
  String stageLabel,
) async {
  await tester.tap(stageDropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(stageLabel).last);
  await tester.pumpAndSettle();
}

Finder _stageTitleStartingWith(String prefix) {
  return find.byWidgetPredicate(
    (widget) => widget is Text && (widget.data?.startsWith(prefix) ?? false),
    description: 'Text starting with "$prefix"',
  );
}

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
  Duration step = const Duration(milliseconds: 100),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(step);
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  throw TestFailure(
    'Timed out after ${timeout.inSeconds}s waiting for ${finder.description}.',
  );
}
