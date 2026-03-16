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

      await $(AppBar).$(Icons.chevron_right).tap();
      await $.waitUntilVisible($('More stems'));
      await $(AppBar).$(Icons.chevron_right).tap();
      await $.waitUntilVisible($('Brightened vowels'));

      await $('Play').tap();
      await $.waitUntilVisible($('Repeat'));
    },
  );
}
