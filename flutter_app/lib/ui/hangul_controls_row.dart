import 'package:flutter/material.dart';

import 'control_scope.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

class HangulControlsRow extends StatelessWidget {
  const HangulControlsRow({
    super.key,
    required this.presenter,
    required this.scope,
  });

  final HangulPresenter presenter;
  final ControlScope scope;

  @override
  Widget build(BuildContext context) {
    void playIfRepeat() {
      if (presenter.playHasBeenClicked) {
        presenter.onPlayTapped();
      }
    }

    return Row(
      key: const Key('controls_row'),
      children: [
        FilledButton(
          onPressed: scope == ControlScope.vowel
              ? (presenter.stage1NavEnabled ? presenter.onPreviousStage1 : null)
              : () {
                  presenter.onPreviousConsonant();
                  playIfRepeat();
                },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFF7F7F7),
            foregroundColor: PanelPalette.text,
            minimumSize: const Size(48, 40),
            padding: EdgeInsets.zero,
            shape: const StadiumBorder(),
          ),
          child: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: presenter.playEnabled ? presenter.onPlayTapped : null,
          icon: const Icon(Icons.play_arrow),
          label: Text(
            presenter.playHasBeenClicked ? 'Repeat' : 'Play',
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: scope == ControlScope.vowel
              ? (presenter.stage1NavEnabled ? presenter.onNextStage1 : null)
              : () {
                  presenter.onNextConsonant();
                  playIfRepeat();
                },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFF7F7F7),
            foregroundColor: PanelPalette.text,
            minimumSize: const Size(48, 40),
            padding: EdgeInsets.zero,
            shape: const StadiumBorder(),
          ),
          child: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
