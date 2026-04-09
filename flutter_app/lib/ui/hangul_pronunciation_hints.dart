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
    final List<_HintCartouche> hints = [];
    final bool hasConsonant = presenter.consonantHintText.isNotEmpty;
    final bool hasSyllable = presenter.syllableHintText.isNotEmpty;
    final bool hasTerminating = presenter.terminatingHintText.isNotEmpty;
    final bool hasVowel = presenter.vowelHintText.isNotEmpty;

    if (hasSyllable) {
      hints.add(
        _HintCartouche(
          text: presenter.syllableHintText,
          color: PanelPalette.syllableHintBase,
          emphasizeSoundsLikeValue: true,
        ),
      );
    }
    if (hasConsonant) {
      hints.add(
        _HintCartouche(
          text: presenter.consonantHintText,
          color: PanelPalette.leadingBase,
        ),
      );
    }
    if (hasVowel) {
      hints.add(
        _HintCartouche(
          text: presenter.vowelHintText,
          color: PanelPalette.vowelBase,
        ),
      );
    }
    if (hasTerminating) {
      hints.add(
        _HintCartouche(
          text: presenter.terminatingHintText,
          color: PanelPalette.finalBase,
        ),
      );
    }

    if (hints.isEmpty) {
      return const SizedBox.expand();
    }

    return SizedBox.expand(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double dividerHeight = 1;
          final int dividerCount = hints.length > 1 ? hints.length - 1 : 0;
          final double totalDividerHeight = dividerCount * dividerHeight;
          final double availableHeight =
              (constraints.maxHeight - totalDividerHeight)
                  .clamp(0, double.infinity);
          final double slotHeight = availableHeight / hints.length;
          final double baseFontSize = (slotHeight * 0.30).clamp(14, 24);
          final List<Widget> children = [];
          for (int i = 0; i < hints.length; i++) {
            children.add(
              SizedBox(
                height: slotHeight,
                child: hints[i].build(
                  baseFontSize: baseFontSize,
                ),
              ),
            );
            if (i < hints.length - 1) {
              children.add(
                Container(
                  height: dividerHeight,
                  color: PanelPalette.divider,
                ),
              );
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          );
        },
      ),
    );
  }
}

class _HintCartouche {
  const _HintCartouche({
    required this.text,
    required this.color,
    this.emphasizeSoundsLikeValue = false,
  });

  final String text;
  final Color color;
  final bool emphasizeSoundsLikeValue;

  Widget build({required double baseFontSize}) {
    const String soundsLikePrefix = 'Sounds like: ';
    final double emphasizedSize = (baseFontSize + 2).clamp(16, 28);
    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.all(2),
      child: Align(
        alignment: Alignment.centerLeft,
        child: emphasizeSoundsLikeValue &&
                text.startsWith(soundsLikePrefix) &&
                text.length > soundsLikePrefix.length
            ? RichText(
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: baseFontSize,
                    fontWeight: FontWeight.w500,
                    height: 1.1,
                  ),
                  children: [
                    const TextSpan(text: soundsLikePrefix),
                    TextSpan(
                      text: text.substring(soundsLikePrefix.length),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: emphasizedSize,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              )
            : Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: baseFontSize,
                  fontWeight: FontWeight.w500,
                  height: 1.1,
                ),
              ),
      ),
    );
  }
}
