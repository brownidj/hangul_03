part of 'hangul_panels_layout.dart';

extension _HangulPanelsControls on _HangulPanelsLayoutState {
  Widget _buildControlsRow({
    required HangulPresenter presenter,
    required PanelsLayoutMetrics metrics,
  }) {
    return SizedBox(
      width: metrics.panelWidth,
      height: PanelsLayoutMetrics.controlsRowHeight,
      child: Row(
        children: [
          if (presenter.isBatchimStage)
            FilledButton.tonal(
              onPressed: () => openBatchimExercisesScreen(presenter),
              child: const Text('Exercises'),
            ),
          const Spacer(),
          HangulControlsRow(presenter: presenter),
        ],
      ),
    );
  }
}
