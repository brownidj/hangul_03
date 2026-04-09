import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/ui/hangul_panels_layout_helpers.dart';
import 'package:hangul_02/ui/layout_constants.dart';

void main() {
  group('computePanelsLayoutMetrics', () {
    test('uses preferred square panel when space is sufficient', () {
      final metrics = computePanelsLayoutMetrics(
        constraints: const BoxConstraints(
          maxWidth: 900,
          maxHeight: 1400,
        ),
        showExercisesPanel: true,
      );

      expect(metrics.panelWidth, closeTo(880, 0.0001));
      expect(metrics.panelHeight, closeTo(880, 0.0001));
      expect(metrics.exercisesPanelHeight, closeTo(352, 0.0001));
      expect(
        metrics.verticalVowelHeight,
        closeTo(metrics.leftPanelHeight, 0.0001),
      );
      expect(
        metrics.composedGlyphHeight,
        closeTo(metrics.leftPanelHeight * 1.25, 0.0001),
      );
      expect(metrics.hintsHeight, greaterThanOrEqualTo(0));
    });

    test('clamps panel/exercises heights when viewport is constrained', () {
      final metrics = computePanelsLayoutMetrics(
        constraints: const BoxConstraints(
          maxWidth: 340,
          maxHeight: 300,
        ),
        showExercisesPanel: true,
      );

      expect(metrics.panelWidth, closeTo(320, 0.0001));
      expect(metrics.exercisesPanelHeight, closeTo(120, 0.0001));
      expect(metrics.panelHeight, closeTo(180, 0.0001));
      expect(metrics.hintsHeight, greaterThanOrEqualTo(0));
    });

    test('supports no-exercises layout path', () {
      final metrics = computePanelsLayoutMetrics(
        constraints: const BoxConstraints(
          maxWidth: 500,
          maxHeight: 320,
        ),
        showExercisesPanel: false,
      );

      expect(metrics.panelWidth, closeTo(480, 0.0001));
      expect(metrics.exercisesPanelHeight, 0);
      expect(metrics.panelHeight, closeTo(236, 0.0001));

      final innerHeight = metrics.panelHeight -
          (LayoutConstants.frameMargin * 2) -
          (LayoutConstants.border * 2);
      expect(
        metrics.leftPanelHeight,
        closeTo((innerHeight - (LayoutConstants.gap * 2)) / 3, 0.0001),
      );
    });
  });

  group('normalizePanelHintText', () {
    test('returns empty string for whitespace-only input', () {
      expect(normalizePanelHintText('   \n\t  '), '');
    });

    test('removes one leading label prefix before colon', () {
      expect(
        normalizePanelHintText('Consonant hint: ㄱ sounds like k/g'),
        'ㄱ sounds like k/g',
      );
      expect(normalizePanelHintText('A:B:C'), 'B:C');
    });

    test('returns trimmed text unchanged when no colon prefix exists', () {
      expect(normalizePanelHintText('  final consonant  '), 'final consonant');
    });
  });
}
