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
    final bool hasConsonant = presenter.consonantHintText.isNotEmpty;
    final bool hasSyllable = presenter.syllableHintText.isNotEmpty;
    final bool hasVowel = presenter.vowelHintText.isNotEmpty;

    void addHint(String text, Color color) {
      children.add(
        Container(
          width: double.infinity,
          color: color,
          padding: const EdgeInsets.all(4),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 19,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    void addDivider() {
      children.add(
        Container(
          height: 1,
          color: PanelPalette.divider,
        ),
      );
    }

    if (hasSyllable) {
      final String text = presenter.syllableHintText;
      const String prefix = 'Approximatly: ';
      if (text.startsWith(prefix) && text.length > prefix.length) {
        children.add(
          Container(
            width: double.infinity,
            color: PanelPalette.syllableHintBase,
            padding: const EdgeInsets.all(4),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  const TextSpan(text: prefix),
                  TextSpan(
                    text: text.substring(prefix.length),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        addHint(text, PanelPalette.syllableHintBase);
      }
    }
    if (hasSyllable && (hasConsonant || hasVowel)) {
      addDivider();
    }
    if (hasConsonant) {
      addHint(presenter.consonantHintText, PanelPalette.leadingBase);
    }
    if (hasSyllable && hasVowel) {
      addDivider();
    }
    if (hasVowel) {
      addHint(presenter.vowelHintText, PanelPalette.vowelBase);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
