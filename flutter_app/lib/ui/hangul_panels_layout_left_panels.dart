part of 'hangul_panels_layout.dart';

extension _HangulPanelsLeftPanels on _HangulPanelsLayoutState {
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
}
