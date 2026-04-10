import 'package:flutter/material.dart';

import 'batchim_exercises_screen.dart';
import 'hangul_controls_row.dart';
import 'hangul_panels_layout_helpers.dart';
import 'hangul_pronunciation_hints.dart';
import 'layout_constants.dart';
import 'panel.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

part 'hangul_panels_layout_sections.dart';
part 'hangul_panels_layout_left_panels.dart';
part 'hangul_panels_layout_right_panels.dart';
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
  static const bool _showExercisesPanel = false;

  @override
  Widget build(BuildContext context) {
    final presenter = widget.presenter;
    return LayoutBuilder(
      builder: (context, constraints) {
        final PanelsLayoutMetrics metrics = computePanelsLayoutMetrics(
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
                const SizedBox(height: PanelsLayoutMetrics.controlsGap),
                _buildControlsRow(presenter: presenter, metrics: metrics),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> openBatchimExercisesScreen(HangulPresenter presenter) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BatchimExercisesScreen(presenter: presenter),
      ),
    );
  }
}
