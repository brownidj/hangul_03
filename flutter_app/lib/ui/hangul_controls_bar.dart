import 'package:flutter/material.dart';

import 'hangul_controls_row.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

class HangulControlsBar extends StatelessWidget {
  const HangulControlsBar({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: const SizedBox.shrink(),
        ),
        const Spacer(),
        HangulControlsRow(
          presenter: presenter,
          scope: presenter.controlScope,
        ),
      ],
    );
  }
}
