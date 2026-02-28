import 'package:flutter_test/flutter_test.dart';

import 'package:hangul_02/composition_root.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const HangulApp());
    expect(find.byType(HangulApp), findsOneWidget);
  });
}
