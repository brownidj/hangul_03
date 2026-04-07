import 'package:flutter/material.dart';

import 'hangul_controls_bar.dart';
import 'hangul_pronunciation_hints.dart';
import 'layout_constants.dart';
import 'panel.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

const String _leadingAnchorTooltip =
    'When this icon is black, you can advance or retreat the leading consonants '
    'and the vowels will play in sequence.';
const String _vowelAnchorTooltip =
    'When this icon is black, you can advance or retreat the vowels and the '
    'leading consonants will play in sequence.';

class HangulPanelsLayout extends StatelessWidget {
  const HangulPanelsLayout({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    final double panelWidth =
        MediaQuery.of(context).size.width - (LayoutConstants.pad * 2);
    final double panelHeight = panelWidth;
    final double innerWidth = panelWidth -
        (LayoutConstants.frameMargin * 2) -
        (LayoutConstants.border * 2);
    final double innerHeight = panelHeight -
        (LayoutConstants.frameMargin * 2) -
        (LayoutConstants.border * 2);
    final double availableHeight = innerHeight - LayoutConstants.gap;
    double topHeight = (availableHeight * 5 / 8) - 50;
    if (topHeight < 0) {
      topHeight = 0;
    }
    if (topHeight > availableHeight) {
      topHeight = availableHeight;
    }
    final double bottomHeight = availableHeight - topHeight;
    final double leftColumnHeight = topHeight;
    double leftTopHeight = (leftColumnHeight - LayoutConstants.gap) / 2;
    if (leftTopHeight < 0) {
      leftTopHeight = 0;
    }
    final double leftBottomHeight = leftTopHeight;

    return Padding(
      padding: const EdgeInsets.only(
        left: LayoutConstants.pad,
        right: LayoutConstants.pad,
        top: 0,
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
                child: Column(
                  children: [
                    SizedBox(
                      height: topHeight,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                SizedBox(
                                  height: leftTopHeight,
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
                                    showControls:
                                        presenter.leadingAnchorSelected,
                                    onPrevious: presenter.onPreviousConsonant,
                                    onNext: presenter.onNextConsonant,
                                    isActive: presenter.leadingActive,
                                    onActivateChanged:
                                        presenter.setLeadingActive,
                                    showActivation: false,
                                    showAnchor: true,
                                    anchorSelected:
                                        presenter.leadingAnchorSelected,
                                    onAnchorPressed:
                                        presenter.toggleLeadingAnchor,
                                    anchorTooltipMessage: _leadingAnchorTooltip,
                                    glyphTopOffset: 18,
                                  ),
                                ),
                                const SizedBox(height: LayoutConstants.gap),
                                SizedBox(
                                  height: leftBottomHeight,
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
                                        (presenter
                                                .verticalVowelAnchorSelected ||
                                            presenter
                                                .horizontalVowelAnchorSelected),
                                    showActivation: false,
                                    showAnchor: true,
                                    anchorSelected: presenter
                                            .horizontalVowelActive &&
                                        (presenter
                                                .verticalVowelAnchorSelected ||
                                            presenter
                                                .horizontalVowelAnchorSelected),
                                    anchorEnabled: !presenter
                                            .verticalVowelActive ||
                                        (presenter.horizontalVowelActive &&
                                            (presenter
                                                    .verticalVowelAnchorSelected ||
                                                presenter
                                                    .horizontalVowelAnchorSelected)),
                                    onAnchorPressed:
                                        presenter.toggleHorizontalVowelAnchor,
                                    anchorTooltipMessage: _vowelAnchorTooltip,
                                    glyphTopOffset: -12,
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
                                  height: leftTopHeight,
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
                                    onPrevious:
                                        presenter.onPreviousVerticalVowel,
                                    onNext: presenter.onNextVerticalVowel,
                                    isActive: presenter.verticalVowelActive,
                                    onActivateChanged:
                                        presenter.setVerticalVowelActive,
                                    showControls: presenter
                                            .verticalVowelActive &&
                                        (presenter
                                                .verticalVowelAnchorSelected ||
                                            presenter
                                                .horizontalVowelAnchorSelected),
                                    showActivation: false,
                                    showAnchor: true,
                                    anchorSelected: presenter
                                            .verticalVowelActive &&
                                        (presenter
                                                .verticalVowelAnchorSelected ||
                                            presenter
                                                .horizontalVowelAnchorSelected),
                                    anchorEnabled: !presenter
                                            .horizontalVowelActive ||
                                        (presenter.verticalVowelActive &&
                                            (presenter
                                                    .verticalVowelAnchorSelected ||
                                                presenter
                                                    .horizontalVowelAnchorSelected)),
                                    onAnchorPressed:
                                        presenter.toggleVerticalVowelAnchor,
                                    anchorTooltipMessage: _vowelAnchorTooltip,
                                    glyphTopOffset: 18,
                                  ),
                                ),
                                const SizedBox(height: LayoutConstants.gap),
                                SizedBox(
                                  height: leftBottomHeight,
                                  child: Panel(
                                    label: presenter.hangulGlyph,
                                    labelStyle: const TextStyle(
                                      fontSize: 140,
                                      fontWeight: FontWeight.w600,
                                      color: PanelPalette.text,
                                    ),
                                    color: Colors.white,
                                    isActive: true,
                                    showActivation: false,
                                    showControls: false,
                                    glyphTopOffset: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: LayoutConstants.gap),
                    SizedBox(
                      height: bottomHeight,
                      child: Row(
                        children: [
                          Expanded(
                            child: Panel(
                              label: presenter.terminatingConsonantGlyph.isEmpty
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
                              onActivateChanged: presenter.setTerminatingActive,
                              showControls: presenter.isBatchimStage &&
                                  presenter.terminatingActive,
                              showActivation: presenter.isBatchimStage,
                              glyphTopOffset: 18,
                            ),
                          ),
                          const SizedBox(width: LayoutConstants.gap),
                          Expanded(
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
            const SizedBox(height: 16),
            HangulControlsBar(presenter: presenter),
          ],
        ),
      ),
    );
  }
}
