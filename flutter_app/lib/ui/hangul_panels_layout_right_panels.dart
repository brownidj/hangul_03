part of 'hangul_panels_layout.dart';

extension _HangulPanelsRightPanels on _HangulPanelsLayoutState {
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
}
