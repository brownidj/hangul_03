import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:hangul_02/composition_root.dart';

void main() {
  patrolTest(
    'android smoke: app launches and reaches learning screen',
    ($) async {
      await $.pumpWidgetAndSettle(const HangulApp());

      await $.waitUntilVisible($('Start'));
      await $('Start').tap();

      await $.waitUntilVisible($(#controls_row));
      await $.waitUntilVisible($('Play'));
      expect($('Play'), findsOneWidget);

      await _moveToFirstStage($);
      await $.waitUntilVisible($("1) Let's start!"));

      await $(AppBar).$(Icons.chevron_right).tap();
      await $.waitUntilVisible($('2) More stems'));
      await $(AppBar).$(Icons.chevron_right).tap();
      await $.waitUntilVisible($('3) Brightened vowels'));

      await $('Play').tap();
      await $.waitUntilVisible($('Repeat'));
    },
  );
}

Future<void> _moveToFirstStage(PatrolIntegrationTester $) async {
  for (var i = 0; i < 6; i++) {
    if (find.text("1) Let's start!").evaluate().isNotEmpty) {
      return;
    }
    await $(AppBar).$(Icons.chevron_left).tap();
    await $.pumpAndSettle();
  }
}
