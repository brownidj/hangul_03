part of 'hangul_panels_layout.dart';

extension _HangulPanelsControls on _HangulPanelsLayoutState {
  Widget _buildControlsRow({
    required HangulPresenter presenter,
    required _PanelsLayoutMetrics metrics,
  }) {
    return SizedBox(
      width: metrics.panelWidth,
      height: _PanelsLayoutMetrics.controlsRowHeight,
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
    );
  }

  Widget _buildExercisesSection({
    required HangulPresenter presenter,
    required _PanelsLayoutMetrics metrics,
    required bool showExercisesPanel,
  }) {
    if (!showExercisesPanel) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        const SizedBox(height: _PanelsLayoutMetrics.sectionGap),
        SizedBox(
          width: metrics.panelWidth,
          height: metrics.exercisesPanelHeight,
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
    );
  }
}
