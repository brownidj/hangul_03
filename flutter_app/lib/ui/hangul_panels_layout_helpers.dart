import 'package:flutter/widgets.dart';

import 'layout_constants.dart';

class PanelsLayoutMetrics {
  const PanelsLayoutMetrics({
    required this.panelWidth,
    required this.panelHeight,
    required this.exercisesPanelHeight,
    required this.leftPanelHeight,
    required this.verticalVowelHeight,
    required this.composedGlyphHeight,
    required this.hintsHeight,
  });

  static const double controlsGap = 12;
  static const double controlsRowHeight = 52;
  static const double sectionGap = 16;
  static const double minExercisesHeight = 220;

  final double panelWidth;
  final double panelHeight;
  final double exercisesPanelHeight;
  final double leftPanelHeight;
  final double verticalVowelHeight;
  final double composedGlyphHeight;
  final double hintsHeight;
}

PanelsLayoutMetrics computePanelsLayoutMetrics({
  required BoxConstraints constraints,
  required bool showExercisesPanel,
}) {
  final double panelWidth = constraints.maxWidth - (LayoutConstants.pad * 2);
  final double availableBodyHeight =
      (constraints.maxHeight - (LayoutConstants.pad * 2))
          .clamp(0, double.infinity);

  double panelHeight = panelWidth;
  double exercisesPanelHeight = 0;
  double reservedHeight =
      PanelsLayoutMetrics.controlsGap + PanelsLayoutMetrics.controlsRowHeight;

  if (showExercisesPanel) {
    exercisesPanelHeight = (panelWidth * 0.40).clamp(
      PanelsLayoutMetrics.minExercisesHeight,
      double.infinity,
    );
    reservedHeight += PanelsLayoutMetrics.sectionGap + exercisesPanelHeight;
  }

  final double totalPreferredHeight = panelHeight + reservedHeight;
  if (totalPreferredHeight > availableBodyHeight) {
    final double remainingHeightForContent = (availableBodyHeight -
            PanelsLayoutMetrics.controlsGap -
            PanelsLayoutMetrics.controlsRowHeight)
        .clamp(0, double.infinity);
    if (showExercisesPanel) {
      final double remainingForPanels =
          (remainingHeightForContent - PanelsLayoutMetrics.sectionGap)
              .clamp(0, double.infinity);
      if (remainingForPanels <= PanelsLayoutMetrics.minExercisesHeight) {
        exercisesPanelHeight = (remainingForPanels * 0.45).clamp(120, 240);
        panelHeight =
            (remainingForPanels - exercisesPanelHeight).clamp(180, panelWidth);
      } else {
        exercisesPanelHeight = PanelsLayoutMetrics.minExercisesHeight;
        panelHeight =
            (remainingForPanels - exercisesPanelHeight).clamp(200, panelWidth);
      }
    } else {
      panelHeight = remainingHeightForContent.clamp(200, panelWidth);
    }
  }

  final double innerHeight = panelHeight -
      (LayoutConstants.frameMargin * 2) -
      (LayoutConstants.border * 2);
  final double leftPanelHeight =
      ((innerHeight - (LayoutConstants.gap * 2)) / 3).clamp(0, double.infinity);
  final double verticalVowelHeight = leftPanelHeight;
  final double composedGlyphHeight = leftPanelHeight * 1.25;
  final double hintsHeight = (innerHeight -
          verticalVowelHeight -
          composedGlyphHeight -
          (LayoutConstants.gap * 2))
      .clamp(0, double.infinity);

  return PanelsLayoutMetrics(
    panelWidth: panelWidth,
    panelHeight: panelHeight,
    exercisesPanelHeight: exercisesPanelHeight,
    leftPanelHeight: leftPanelHeight,
    verticalVowelHeight: verticalVowelHeight,
    composedGlyphHeight: composedGlyphHeight,
    hintsHeight: hintsHeight,
  );
}

String normalizePanelHintText(String raw) {
  final String normalized = raw.trim();
  if (normalized.isEmpty) {
    return '';
  }
  return normalized.replaceFirst(RegExp(r'^[^:]+:\s*'), '');
}
