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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double exercisesWidth = constraints.maxWidth * 0.66;
              final double exampleWidth =
                  (constraints.maxWidth - exercisesWidth - LayoutConstants.gap)
                      .clamp(0, double.infinity);

              return Row(
                children: [
                  SizedBox(
                    width: exercisesWidth,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red, width: 1),
                      ),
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
                  ),
                  const SizedBox(width: LayoutConstants.gap),
                  SizedBox(
                    width: exampleWidth,
                    child: const Panel(
                      label: 'example',
                      labelStyle: TextStyle(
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
                      glyphTopOffset: 0,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
