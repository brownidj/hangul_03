import 'package:flutter/material.dart';

import 'presenters/hangul_presenter.dart';

const String _brightenedVowelsStageName = '3) Brightened vowels';
const String _brightenedVowelsTooltipMessage =
    "Brightened vowels (high frequency): \n• We've added ㅐ, ㅔ "
    "(very common; many modern speakers merge them-fine, but we still teach "
    "both spellings). \n• ㅚ and ㅟ the horizontal brightened vowels are now "
    'taught in a different stage.';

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

        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: presenter.stageName == _brightenedVowelsStageName
              ? Tooltip(
                  message: _brightenedVowelsTooltipMessage,
                  triggerMode: TooltipTriggerMode.longPress,
                  showDuration: const Duration(seconds: 10),
                  child: selector,
                )
              : selector,
        );
      },
    );
  }
}
