part of 'hangul_panels_layout.dart';

const String _leadingAnchorTooltip =
    'When this icon is black, you can advance or retreat the leading consonants '
    'and the vowels will play in sequence.';
const String _vowelAnchorTooltip =
    'When this icon is black, you can advance or retreat the vowels and the '
    'leading consonants will play in sequence.';
const String _terminatingAnchorTooltip =
    'When this icon is black, you can advance or retreat the terminating '
    'consonants while leading consonants and vowels stay fixed.';

extension _HangulPanelsSections on _HangulPanelsLayoutState {
  Widget _buildPanelsCard({
    required HangulPresenter presenter,
    required PanelsLayoutMetrics metrics,
  }) {
    return Container(
      width: metrics.panelWidth,
      height: metrics.panelHeight,
      decoration: const BoxDecoration(color: Colors.white),
      child: Padding(
        padding: const EdgeInsets.all(LayoutConstants.frameMargin),
        child: Row(
          children: [
            Expanded(
              child: _buildLeftPanels(
                presenter: presenter,
                leftPanelHeight: metrics.leftPanelHeight,
              ),
            ),
            const SizedBox(width: LayoutConstants.gap),
            Expanded(
              child: _buildRightPanels(
                presenter: presenter,
                verticalVowelHeight: metrics.verticalVowelHeight,
                composedGlyphHeight: metrics.composedGlyphHeight,
                hintsHeight: metrics.hintsHeight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftPanels({
    required HangulPresenter presenter,
    required double leftPanelHeight,
  }) {
    return Column(
      children: [
        SizedBox(
          height: leftPanelHeight,
          child: Stack(
            children: [
              Panel(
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
                anchorSelected: presenter.leadingAnchorSelected,
                anchorEnabled: presenter.leadingAnchorEnabled,
                onAnchorPressed: presenter.toggleLeadingAnchor,
                anchorTooltipMessage: _leadingAnchorTooltip,
                glyphTopOffset: 18,
              ),
              if (_leadingPanelHintText(presenter).isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  child: Text(
                    _leadingPanelHintText(presenter),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: PanelPalette.text,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: LayoutConstants.gap),
        SizedBox(
          height: leftPanelHeight,
          child: Stack(
            children: [
              Panel(
                label: presenter.horizontalVowelGlyph,
                labelStyle: const TextStyle(
                  fontSize: 140,
                  fontWeight: FontWeight.w600,
                  color: PanelPalette.text,
                ),
                color: presenter.horizontalVowelActive
                    ? PanelPalette.vowelHit
                    : PanelPalette.vowelBase,
                onPrevious: presenter.onPreviousHorizontalVowel,
                onNext: presenter.onNextHorizontalVowel,
                isActive: presenter.horizontalVowelActive,
                onActivateChanged: presenter.setHorizontalVowelActive,
                showControls: presenter.horizontalVowelActive &&
                    (presenter.verticalVowelAnchorSelected ||
                        presenter.horizontalVowelAnchorSelected),
                showActivation: false,
                showAnchor: true,
                anchorSelected: presenter.horizontalVowelActive &&
                    (presenter.verticalVowelAnchorSelected ||
                        presenter.horizontalVowelAnchorSelected),
                anchorEnabled: !presenter.isBatchimStage &&
                    (!presenter.verticalVowelActive ||
                        (presenter.horizontalVowelActive &&
                            (presenter.verticalVowelAnchorSelected ||
                                presenter.horizontalVowelAnchorSelected))),
                onAnchorPressed: presenter.toggleHorizontalVowelAnchor,
                anchorTooltipMessage: _vowelAnchorTooltip,
                glyphTopOffset: -12,
              ),
              if (presenter.horizontalVowelActive &&
                  normalizePanelHintText(presenter.vowelHintText).isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  child: Text(
                    normalizePanelHintText(presenter.vowelHintText),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: PanelPalette.text,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: LayoutConstants.gap),
        SizedBox(
          height: leftPanelHeight,
          child: (() {
            if (!presenter.isBatchimStage) {
              return const Panel(
                label: 'Terminating consonant is not used yet.',
                labelStyle: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: PanelPalette.text,
                ),
                color: PanelPalette.finalBase,
                isActive: true,
                showActivation: false,
                showControls: false,
                showAnchor: false,
                centerLabelVertically: true,
                labelAlignment: Alignment.center,
                labelTextAlign: TextAlign.center,
                labelPadding: EdgeInsets.symmetric(horizontal: 16),
                glyphTopOffset: 0,
              );
            }
            return Stack(
              children: [
                Panel(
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
                  onPrevious: presenter.onPreviousTerminatingConsonant,
                  onNext: presenter.onNextTerminatingConsonant,
                  showControls: presenter.terminatingActive &&
                      presenter.terminatingAnchorSelected,
                  showActivation: false,
                  showAnchor: true,
                  anchorSelected: presenter.terminatingActive &&
                      presenter.terminatingAnchorSelected,
                  anchorEnabled: presenter.terminatingActive,
                  onAnchorPressed: presenter.toggleTerminatingAnchor,
                  anchorTooltipMessage: _terminatingAnchorTooltip,
                  glyphTopOffset: 18,
                ),
                if (normalizePanelHintText(presenter.terminatingHintText)
                    .isNotEmpty)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: Text(
                      normalizePanelHintText(presenter.terminatingHintText),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: PanelPalette.text,
                      ),
                    ),
                  ),
              ],
            );
          })(),
        ),
      ],
    );
  }

  Widget _buildRightPanels({
    required HangulPresenter presenter,
    required double verticalVowelHeight,
    required double composedGlyphHeight,
    required double hintsHeight,
  }) {
    return Column(
      children: [
        SizedBox(
          height: verticalVowelHeight,
          child: Stack(
            children: [
              Panel(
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
                onActivateChanged: presenter.setVerticalVowelActive,
                showControls: presenter.verticalVowelActive &&
                    (presenter.verticalVowelAnchorSelected ||
                        presenter.horizontalVowelAnchorSelected),
                showActivation: false,
                showAnchor: true,
                anchorSelected: presenter.verticalVowelActive &&
                    (presenter.verticalVowelAnchorSelected ||
                        presenter.horizontalVowelAnchorSelected),
                anchorEnabled: !presenter.isBatchimStage &&
                    (!presenter.horizontalVowelActive ||
                        (presenter.verticalVowelActive &&
                            (presenter.verticalVowelAnchorSelected ||
                                presenter.horizontalVowelAnchorSelected))),
                onAnchorPressed: presenter.toggleVerticalVowelAnchor,
                anchorTooltipMessage: _vowelAnchorTooltip,
                glyphTopOffset: 18,
              ),
              if (presenter.verticalVowelActive &&
                  normalizePanelHintText(presenter.vowelHintText).isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  child: Text(
                    normalizePanelHintText(presenter.vowelHintText),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: PanelPalette.text,
                    ),
                  ),
                ),
            ],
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
            labelWidget: HangulPronunciationHints(presenter: presenter),
            glyphTopOffset: 0,
          ),
        ),
      ],
    );
  }

  String _leadingPanelHintText(HangulPresenter presenter) {
    return normalizePanelHintText(presenter.consonantHintText);
  }
}
