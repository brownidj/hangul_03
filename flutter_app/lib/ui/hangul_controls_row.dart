import 'package:flutter/material.dart';

import 'control_scope.dart';
import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

class HangulControlsRow extends StatelessWidget {
  const HangulControlsRow({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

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
        Tooltip(
          message: 'Auto mode',
          child: FilledButton(
            onPressed: null,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF7F7F7),
              foregroundColor: PanelPalette.text,
              disabledBackgroundColor: const Color(0xFFE5E7EB),
              disabledForegroundColor: const Color(0xFF6B7280),
              minimumSize: const Size(40, 40),
              padding: EdgeInsets.zero,
              shape: const StadiumBorder(),
            ),
            child: const Icon(Icons.autorenew, size: 18),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: (presenter.leadingAnchorSelected ||
                  presenter.terminatingAnchorSelected)
              ? (presenter.stage1NavEnabled ? presenter.onPreviousStage1 : null)
              : (presenter.verticalVowelAnchorSelected ||
                      presenter.horizontalVowelAnchorSelected)
                  ? () {
                      presenter.onPreviousConsonant();
                      playIfRepeat();
                    }
                  : null,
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
          onPressed: (presenter.leadingAnchorSelected ||
                  presenter.terminatingAnchorSelected)
              ? (presenter.stage1NavEnabled ? presenter.onNextStage1 : null)
              : (presenter.verticalVowelAnchorSelected ||
                      presenter.horizontalVowelAnchorSelected)
                  ? () {
                      presenter.onNextConsonant();
                      playIfRepeat();
                    }
                  : null,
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
