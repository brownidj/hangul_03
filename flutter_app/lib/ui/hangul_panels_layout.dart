import 'package:flutter/material.dart';

import 'hangul_batchim_exercises.dart';
import 'hangul_controls_row.dart';
import 'hangul_pronunciation_hints.dart';
import 'layout_constants.dart';
import 'panel.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';
import 'stage_app_bar_actions.dart';

const String _leadingAnchorTooltip =
    'When this icon is black, you can advance or retreat the leading consonants '
    'and the vowels will play in sequence.';
const String _vowelAnchorTooltip =
    'When this icon is black, you can advance or retreat the vowels and the '
    'leading consonants will play in sequence.';
const String _terminatingAnchorTooltip =
    'When this icon is black, you can advance or retreat the terminating '
    'consonants while leading consonants and vowels stay fixed.';

class HangulPanelsLayout extends StatefulWidget {
  const HangulPanelsLayout({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  State<HangulPanelsLayout> createState() => _HangulPanelsLayoutState();
}

class _HangulPanelsLayoutState extends State<HangulPanelsLayout> {
  late final ScrollController _exercisesScrollController;
  static const bool _showExercisesPanel = false;

  @override
  void initState() {
    super.initState();
    _exercisesScrollController = ScrollController();
  }

  @override
  void dispose() {
    _exercisesScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final presenter = widget.presenter;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double panelWidth =
            constraints.maxWidth - (LayoutConstants.pad * 2);
        final double availableBodyHeight = constraints.maxHeight;
        const double controlsGap = 12;
        const double controlsRowHeight = 52;
        const double sectionGap = 16;
        const double minExercisesHeight = 220;

        double panelHeight = panelWidth;
        double exercisesPanelHeight = 0;
        double reservedHeight = controlsGap + controlsRowHeight;
        if (_showExercisesPanel) {
          exercisesPanelHeight =
              (panelWidth * 0.40).clamp(minExercisesHeight, double.infinity);
          reservedHeight += sectionGap + exercisesPanelHeight;
        }
        final double totalPreferredHeight = panelHeight + reservedHeight;
        if (totalPreferredHeight > availableBodyHeight) {
          final double remainingHeightForContent =
              (availableBodyHeight - controlsGap - controlsRowHeight)
                  .clamp(0, double.infinity);
          if (_showExercisesPanel) {
            final double remainingForPanels =
                (remainingHeightForContent - sectionGap)
                    .clamp(0, double.infinity);
            if (remainingForPanels <= minExercisesHeight) {
              exercisesPanelHeight =
                  (remainingForPanels * 0.45).clamp(120, 240);
              panelHeight = (remainingForPanels - exercisesPanelHeight)
                  .clamp(180, panelWidth);
            } else {
              exercisesPanelHeight = minExercisesHeight;
              panelHeight = (remainingForPanels - exercisesPanelHeight)
                  .clamp(200, panelWidth);
            }
          } else {
            panelHeight = remainingHeightForContent.clamp(200, panelWidth);
          }
        }

        final double gap = LayoutConstants.gap;
        final double innerHeight = panelHeight -
            (LayoutConstants.frameMargin * 2) -
            (LayoutConstants.border * 2);
        final double leftPanelHeight =
            ((innerHeight - (gap * 2)) / 3).clamp(0, double.infinity);
        final double verticalVowelHeight = leftPanelHeight;
        final double composedGlyphHeight = leftPanelHeight * 1.25;
        final double hintsHeight = (innerHeight -
                verticalVowelHeight -
                composedGlyphHeight -
                (gap * 2))
            .clamp(0, double.infinity);

        return Padding(
          padding: const EdgeInsets.only(
            left: LayoutConstants.pad,
            right: LayoutConstants.pad,
            top: LayoutConstants.pad,
            bottom: LayoutConstants.pad,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: panelWidth,
                  height: panelHeight,
                  decoration: const BoxDecoration(color: Colors.white),
                  child: Padding(
                    padding: const EdgeInsets.all(LayoutConstants.frameMargin),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              SizedBox(
                                height: leftPanelHeight,
                                child: Panel(
                                  label: presenter.consonantGlyph,
                                  labelStyle: const TextStyle(
                                    fontSize: 140,
                                    fontWeight: FontWeight.w600,
                                    color: PanelPalette.text,
                                  ),
                                  color: presenter.leadingActive
                                      ? PanelPalette.leadingHit
                                      : PanelPalette.leadingBase,
                                  showControls: presenter.leadingAnchorSelected,
                                  onPrevious: presenter.onPreviousConsonant,
                                  onNext: presenter.onNextConsonant,
                                  isActive: presenter.leadingActive,
                                  onActivateChanged: presenter.setLeadingActive,
                                  showActivation: false,
                                  showAnchor: true,
                                  anchorSelected:
                                      presenter.leadingAnchorSelected,
                                  anchorEnabled: presenter.leadingAnchorEnabled,
                                  onAnchorPressed:
                                      presenter.toggleLeadingAnchor,
                                  anchorTooltipMessage: _leadingAnchorTooltip,
                                  glyphTopOffset: 18,
                                ),
                              ),
                              const SizedBox(height: LayoutConstants.gap),
                              SizedBox(
                                height: leftPanelHeight,
                                child: Panel(
                                  label: presenter.horizontalVowelGlyph,
                                  labelStyle: const TextStyle(
                                    fontSize: 140,
                                    fontWeight: FontWeight.w600,
                                    color: PanelPalette.text,
                                  ),
                                  color: presenter.horizontalVowelActive
                                      ? PanelPalette.vowelHit
                                      : PanelPalette.vowelBase,
                                  onPrevious:
                                      presenter.onPreviousHorizontalVowel,
                                  onNext: presenter.onNextHorizontalVowel,
                                  isActive: presenter.horizontalVowelActive,
                                  onActivateChanged:
                                      presenter.setHorizontalVowelActive,
                                  showControls: presenter
                                          .horizontalVowelActive &&
                                      (presenter.verticalVowelAnchorSelected ||
                                          presenter
                                              .horizontalVowelAnchorSelected),
                                  showActivation: false,
                                  showAnchor: true,
                                  anchorSelected: presenter
                                          .horizontalVowelActive &&
                                      (presenter.verticalVowelAnchorSelected ||
                                          presenter
                                              .horizontalVowelAnchorSelected),
                                  anchorEnabled: !presenter.isBatchimStage &&
                                      (!presenter.verticalVowelActive ||
                                          (presenter.horizontalVowelActive &&
                                              (presenter
                                                      .verticalVowelAnchorSelected ||
                                                  presenter
                                                      .horizontalVowelAnchorSelected))),
                                  onAnchorPressed:
                                      presenter.toggleHorizontalVowelAnchor,
                                  anchorTooltipMessage: _vowelAnchorTooltip,
                                  glyphTopOffset: -12,
                                ),
                              ),
                              const SizedBox(height: LayoutConstants.gap),
                              SizedBox(
                                height: leftPanelHeight,
                                child: Panel(
                                  label: presenter
                                          .terminatingConsonantGlyph.isEmpty
                                      ? 'Terminating Consonant'
                                      : presenter.terminatingConsonantGlyph,
                                  labelStyle: const TextStyle(
                                    fontSize: 140,
                                    fontWeight: FontWeight.w600,
                                    color: PanelPalette.text,
                                  ),
                                  color: presenter.terminatingActive
                                      ? PanelPalette.finalHit
                                      : PanelPalette.finalBase,
                                  isActive: presenter.terminatingActive,
                                  onPrevious:
                                      presenter.onPreviousTerminatingConsonant,
                                  onNext: presenter.onNextTerminatingConsonant,
                                  showControls: presenter.isBatchimStage &&
                                      presenter.terminatingActive &&
                                      presenter.terminatingAnchorSelected,
                                  showActivation: false,
                                  showAnchor: presenter.isBatchimStage,
                                  anchorSelected: presenter.isBatchimStage &&
                                      presenter.terminatingActive &&
                                      presenter.terminatingAnchorSelected,
                                  anchorEnabled: presenter.isBatchimStage &&
                                      presenter.terminatingActive,
                                  onAnchorPressed:
                                      presenter.toggleTerminatingAnchor,
                                  anchorTooltipMessage:
                                      _terminatingAnchorTooltip,
                                  glyphTopOffset: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: LayoutConstants.gap),
                        Expanded(
                          child: Column(
                            children: [
                              SizedBox(
                                height: verticalVowelHeight,
                                child: Panel(
                                  label: presenter.verticalVowelGlyph,
                                  labelStyle: const TextStyle(
                                    fontSize: 140,
                                    fontWeight: FontWeight.w600,
                                    color: PanelPalette.text,
                                  ),
                                  color: presenter.verticalVowelActive
                                      ? PanelPalette.vowelHit
                                      : PanelPalette.vowelBase,
                                  onPrevious: presenter.onPreviousVerticalVowel,
                                  onNext: presenter.onNextVerticalVowel,
                                  isActive: presenter.verticalVowelActive,
                                  onActivateChanged:
                                      presenter.setVerticalVowelActive,
                                  showControls: presenter.verticalVowelActive &&
                                      (presenter.verticalVowelAnchorSelected ||
                                          presenter
                                              .horizontalVowelAnchorSelected),
                                  showActivation: false,
                                  showAnchor: true,
                                  anchorSelected: presenter
                                          .verticalVowelActive &&
                                      (presenter.verticalVowelAnchorSelected ||
                                          presenter
                                              .horizontalVowelAnchorSelected),
                                  anchorEnabled: !presenter.isBatchimStage &&
                                      (!presenter.horizontalVowelActive ||
                                          (presenter.verticalVowelActive &&
                                              (presenter
                                                      .verticalVowelAnchorSelected ||
                                                  presenter
                                                      .horizontalVowelAnchorSelected))),
                                  onAnchorPressed:
                                      presenter.toggleVerticalVowelAnchor,
                                  anchorTooltipMessage: _vowelAnchorTooltip,
                                  glyphTopOffset: 18,
                                ),
                              ),
                              const SizedBox(height: LayoutConstants.gap),
                              SizedBox(
                                height: composedGlyphHeight,
                                child: Panel(
                                  label: '',
                                  color: Colors.white,
                                  isActive: true,
                                  showActivation: false,
                                  showControls: false,
                                  centerLabelVertically: true,
                                  labelPadding: const EdgeInsets.all(16),
                                  labelWidget: FittedBox(
                                    fit: BoxFit.contain,
                                    child: Text(
                                      presenter.hangulGlyph,
                                      style: const TextStyle(
                                        fontSize: 280,
                                        fontWeight: FontWeight.w600,
                                        color: PanelPalette.text,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                  glyphTopOffset: 0,
                                ),
                              ),
                              const SizedBox(height: LayoutConstants.gap),
                              SizedBox(
                                height: hintsHeight,
                                child: Panel(
                                  label: '',
                                  labelStyle: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500,
                                    color: PanelPalette.text,
                                  ),
                                  color: Colors.white,
                                  isActive: true,
                                  showActivation: false,
                                  showControls: false,
                                  centerLabelVertically: true,
                                  labelAlignment: Alignment.topLeft,
                                  labelTextAlign: TextAlign.left,
                                  labelPadding: EdgeInsets.zero,
                                  labelWidget: HangulPronunciationHints(
                                      presenter: presenter),
                                  glyphTopOffset: 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: controlsGap),
                SizedBox(
                  width: panelWidth,
                  height: controlsRowHeight,
                  child: Row(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: BatchimActivityDropdown(presenter: presenter),
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerRight,
                        child: HangulControlsRow(presenter: presenter),
                      ),
                    ],
                  ),
                ),
                if (_showExercisesPanel) ...[
                  const SizedBox(height: sectionGap),
                  SizedBox(
                    width: panelWidth,
                    height: exercisesPanelHeight,
                    child: Panel(
                      label: 'Exercises',
                      labelStyle: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: PanelPalette.text,
                      ),
                      color: Colors.white,
                      isActive: true,
                      showActivation: false,
                      showControls: false,
                      labelAlignment: Alignment.topLeft,
                      labelTextAlign: TextAlign.left,
                      labelPadding: EdgeInsets.zero,
                      labelWidget: Scrollbar(
                        controller: _exercisesScrollController,
                        thumbVisibility: true,
                        trackVisibility: true,
                        child: SingleChildScrollView(
                          controller: _exercisesScrollController,
                          child: HangulBatchimExercises(
                            presenter: presenter,
                          ),
                        ),
                      ),
                      glyphTopOffset: 0,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
