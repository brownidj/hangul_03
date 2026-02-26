import 'package:flutter_test/flutter_test.dart';

import 'package:hangul_02/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const HangulApp());
    expect(find.byType(HangulApp), findsOneWidget);
  }, skip: true);
}
