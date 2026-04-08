import 'package:flutter/material.dart';

import 'hangul_batchim_exercises.dart';
import 'hangul_controls_row.dart';
import 'hangul_pronunciation_hints.dart';
import 'layout_constants.dart';
import 'panel.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';
import 'stage_app_bar_actions.dart';

part 'hangul_panels_layout_metrics.dart';
part 'hangul_panels_layout_sections.dart';
part 'hangul_panels_layout_controls.dart';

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
        final _PanelsLayoutMetrics metrics = _computePanelsLayoutMetrics(
          constraints: constraints,
          showExercisesPanel: _showExercisesPanel,
        );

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
                _buildPanelsCard(presenter: presenter, metrics: metrics),
                const SizedBox(height: _PanelsLayoutMetrics.controlsGap),
                _buildControlsRow(presenter: presenter, metrics: metrics),
                _buildExercisesSection(
                  presenter: presenter,
                  metrics: metrics,
                  showExercisesPanel: _showExercisesPanel,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
