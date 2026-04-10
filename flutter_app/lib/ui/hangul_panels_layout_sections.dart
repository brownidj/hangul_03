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

  String _leadingPanelHintText(HangulPresenter presenter) {
    return normalizePanelHintText(presenter.consonantHintText);
  }
}
