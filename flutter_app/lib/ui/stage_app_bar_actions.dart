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
        final Widget selector = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Lesson:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minHeight: 34),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD1D5DB)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: presenter.stageIndex,
                  isDense: true,
                  icon: const Icon(
                    Icons.expand_more,
                    size: 16,
                    color: Color(0xFF4B5563),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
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
                  onChanged: (stageIndex) {
                    if (stageIndex == null) {
                      return;
                    }
                    presenter.onSelectStage(stageIndex);
                  },
                ),
              ),
            ),
          ],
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

class BatchimActivityDropdown extends StatefulWidget {
  const BatchimActivityDropdown({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  State<BatchimActivityDropdown> createState() =>
      _BatchimActivityDropdownState();
}

class _BatchimActivityDropdownState extends State<BatchimActivityDropdown> {
  late BatchimActivityMode _selectedMode;

  @override
  void initState() {
    super.initState();
    _selectedMode = _effectiveModeForPresenter();
  }

  static final List<BatchimActivityMode> _exerciseModes = BatchimActivityMode
      .values
      .where((mode) => mode != BatchimActivityMode.learn)
      .toList(growable: false);

  BatchimActivityMode _effectiveModeForPresenter() {
    final BatchimActivityMode mode = widget.presenter.batchimActivityMode;
    return _exerciseModes.contains(mode) ? mode : _exerciseModes.first;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.presenter,
      builder: (context, _) {
        if (!widget.presenter.isBatchimStage) {
          return const SizedBox.shrink();
        }
        final BatchimActivityMode presenterMode = _effectiveModeForPresenter();
        if (_selectedMode != presenterMode) {
          _selectedMode = presenterMode;
        }
        return Tooltip(
          message: 'Batchim activity',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Exercise:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minHeight: 34),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<BatchimActivityMode>(
                    value: _selectedMode,
                    isDense: true,
                    icon: const Icon(
                      Icons.expand_more,
                      size: 16,
                      color: Color(0xFF4B5563),
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                    items: [
                      for (final mode in _exerciseModes)
                        DropdownMenuItem<BatchimActivityMode>(
                          value: mode,
                          child:
                              Text(widget.presenter.batchimActivityLabel(mode)),
                        ),
                    ],
                    onChanged: (mode) {
                      if (mode == null) {
                        return;
                      }
                      widget.presenter.setBatchimActivityMode(mode);
                      setState(() {
                        _selectedMode = mode;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
