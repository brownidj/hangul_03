import 'package:flutter/material.dart';

import 'presenters/hangul_presenter.dart';

const String _brightenedVowelsStageName = '3) Brightened vowels';
const String _batchimBasicsStage1Name = '9) Batchim basics (1)';
const String _batchimBasicsStage2Name = '10) Batchim basics (2)';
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
        final Widget selector = _ChipMenuButton<int>(
          value: presenter.stageIndex,
          label: 'Lessons',
          items: [
            for (var i = 0; i < presenter.stageNames.length; i++)
              _ChipMenuItem<int>(value: i, label: presenter.stageNames[i]),
          ],
          onSelected: presenter.onSelectStage,
        );
        final String? tooltipMessage =
            presenter.stageName == _brightenedVowelsStageName
                ? _brightenedVowelsTooltipMessage
                : presenter.stageName == _batchimBasicsStage1Name ||
                        presenter.stageName == _batchimBasicsStage2Name
                    ? _batchimBasicsTooltipMessage
                    : null;

        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: tooltipMessage == null
              ? selector
              : Tooltip(
                  message: tooltipMessage,
                  triggerMode: TooltipTriggerMode.longPress,
                  showDuration: const Duration(seconds: 10),
                  child: selector,
                ),
        );
      },
    );
  }
}

class BatchimActivityDropdown extends StatelessWidget {
  const BatchimActivityDropdown({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: presenter,
      builder: (context, _) {
        if (!presenter.isBatchimStage) {
          return const SizedBox.shrink();
        }
        return Tooltip(
          message: 'Batchim activity',
          child: _ChipMenuButton<BatchimActivityMode>(
            value: presenter.batchimActivityMode,
            label: 'Exercises',
            items: [
              for (final mode in presenter.batchimActivityModes)
                if (mode != BatchimActivityMode.learn)
                  _ChipMenuItem<BatchimActivityMode>(
                    value: mode,
                    label: presenter.batchimActivityLabel(mode),
                  ),
            ],
            onSelected: presenter.setBatchimActivityMode,
          ),
        );
      },
    );
  }
}

class _ChipMenuItem<T> {
  const _ChipMenuItem({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class _ChipMenuButton<T> extends StatelessWidget {
  const _ChipMenuButton({
    required this.value,
    required this.label,
    required this.items,
    required this.onSelected,
  });

  final T value;
  final String label;
  final List<_ChipMenuItem<T>> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      tooltip: '',
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      color: Colors.white,
      itemBuilder: (context) {
        return [
          for (final item in items)
            PopupMenuItem<T>(
              value: item.value,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  if (item.value == value)
                    const Icon(Icons.check, size: 16, color: Color(0xFF1F2937)),
                ],
              ),
            ),
        ];
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.expand_more,
              size: 16,
              color: Color(0xFF4B5563),
            ),
          ],
        ),
      ),
    );
  }
}
