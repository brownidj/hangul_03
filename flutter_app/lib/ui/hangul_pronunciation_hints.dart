import 'package:flutter/material.dart';

import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

class HangulPronunciationHints extends StatelessWidget {
  const HangulPronunciationHints({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];
    if (presenter.consonantHintText.isNotEmpty) {
      children.add(
        Container(
          width: double.infinity,
          color: PanelPalette.leadingBase,
          padding: const EdgeInsets.all(4),
          child: Text(
            presenter.consonantHintText,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }
    if (presenter.consonantHintText.isNotEmpty &&
        presenter.vowelHintText.isNotEmpty) {
      children.add(
        Container(
          height: 1,
          color: PanelPalette.divider,
        ),
      );
    }
    if (presenter.vowelHintText.isNotEmpty) {
      children.add(
        Container(
          width: double.infinity,
          color: PanelPalette.vowelBase,
          padding: const EdgeInsets.all(4),
          child: Text(
            presenter.vowelHintText,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
