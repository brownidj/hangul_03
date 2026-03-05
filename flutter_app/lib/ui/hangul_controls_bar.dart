import 'package:flutter/material.dart';

import 'control_scope.dart';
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
    final scope = presenter.controlScope;
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            children: [
              const Text(
                '⚓',
                style: TextStyle(
                  fontSize: 18,
                  color: PanelPalette.text,
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<ControlScope>(
                value: scope,
                items: ControlScope.values
                    .map(
                      (scope) => DropdownMenuItem(
                        value: scope,
                        child: Text(scope.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  presenter.setControlScope(value);
                },
              ),
            ],
          ),
        ),
        const Spacer(),
        HangulControlsRow(
          presenter: presenter,
          scope: scope,
        ),
      ],
    );
  }
}
