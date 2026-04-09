import 'package:flutter/material.dart';

import 'hangul_controls_row.dart';
import 'presenters/hangul_presenter.dart';

class HangulControlsBar extends StatelessWidget {
  const HangulControlsBar({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HangulControlsRow(
        presenter: presenter,
      ),
    );
  }
}
