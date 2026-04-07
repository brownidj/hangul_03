import 'package:flutter/material.dart';

import 'presenters/hangul_presenter.dart';

const String _brightenedVowelsStageName = '3) Brightened vowels';
const String _batchimBasicsStageName = '9) Batchim basics';
const String _brightenedVowelsTooltipMessage =
    "Brightened vowels (high frequency): \n• We've added ㅐ, ㅔ "
    "(very common; many modern speakers merge them-fine, but we still teach "
    "both spellings). \n• ㅚ and ㅟ the horizontal brightened vowels are now "
    'taught in a different stage.';
const String _batchimBasicsTooltipMessage =
    "Batchim (final consonant) basics:\n"
    "• Syllables can be C+V+(final).\n"
    "• Start with finals: ㄱ ㄴ ㄷ ㄹ ㅁ ㅂ ㅇ.\n"
    "• Final sounds collapse to 7 buckets.\n"
    "• Big rule: ㄷ/ㅌ/ㅅ/ㅆ/ㅈ/ㅊ/ㅎ often end as clipped [t̚].";

class StageAppBarActions extends StatelessWidget {
  const StageAppBarActions({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: presenter,
      builder: (context, _) {
        final Widget selector = DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: presenter.stageIndex,
            icon: const Icon(Icons.arrow_drop_down, size: 18),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
            items: [
              for (var i = 0; i < presenter.stageNames.length; i++)
                DropdownMenuItem<int>(
                  value: i,
                  child: Text(presenter.stageNames[i]),
                ),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }
              presenter.onSelectStage(value);
            },
          ),
        );
        final Widget? batchimActivitySelector = presenter.isBatchimStage
            ? DropdownButtonHideUnderline(
                child: DropdownButton<BatchimActivityMode>(
                  value: presenter.batchimActivityMode,
                  icon: const Icon(Icons.arrow_drop_down, size: 18),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                  items: [
                    for (final mode in presenter.batchimActivityModes)
                      DropdownMenuItem<BatchimActivityMode>(
                        value: mode,
                        child: Text(presenter.batchimActivityLabel(mode)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    presenter.setBatchimActivityMode(value);
                  },
                ),
              )
            : null;

        final String? tooltipMessage =
            presenter.stageName == _brightenedVowelsStageName
                ? _brightenedVowelsTooltipMessage
                : presenter.stageName == _batchimBasicsStageName
                    ? _batchimBasicsTooltipMessage
                    : null;

        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              tooltipMessage == null
                  ? selector
                  : Tooltip(
                      message: tooltipMessage,
                      triggerMode: TooltipTriggerMode.longPress,
                      showDuration: const Duration(seconds: 10),
                      child: selector,
                    ),
              if (batchimActivitySelector != null) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Stage 9 activity',
                  child: batchimActivitySelector,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
