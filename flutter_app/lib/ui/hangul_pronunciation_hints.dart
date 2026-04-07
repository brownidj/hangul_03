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
    if (presenter.isBatchimStage &&
        presenter.batchimActivityMode != BatchimActivityMode.learn) {
      return _BatchimExerciseView(presenter: presenter);
    }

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

class _BatchimExerciseView extends StatelessWidget {
  const _BatchimExerciseView({required this.presenter});

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    final String title =
        presenter.batchimActivityLabel(presenter.batchimActivityMode);
    final int index = presenter.exerciseIndex + 1;
    final int count = presenter.exerciseCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          color: PanelPalette.syllableHintBase,
          padding: const EdgeInsets.all(6),
          child: Text(
            '$title ($index/$count)',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildBody(),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.tonal(
              onPressed: presenter.nextBatchimExerciseItem,
              child: const Text('Next item'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBody() {
    return switch (presenter.batchimActivityMode) {
      BatchimActivityMode.exerciseA => _buildExerciseA(),
      BatchimActivityMode.exerciseB => _buildExerciseB(),
      BatchimActivityMode.exerciseC => _buildExerciseC(),
      BatchimActivityMode.learn => const SizedBox.shrink(),
    };
  }

  Widget _buildExerciseA() {
    final question = presenter.exerciseAQuestion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question.prompt,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          question.words.join('  /  '),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton(
              onPressed: () => presenter.submitExerciseAAnswer(true),
              child: const Text('Same'),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () => presenter.submitExerciseAAnswer(false),
              child: const Text('Different'),
            ),
          ],
        ),
        _feedback(),
      ],
    );
  }

  Widget _buildExerciseB() {
    final question = presenter.exerciseBQuestion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Which final sound bucket does this end with?',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          question.word,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final bucket in presenter.batchimBuckets)
              FilledButton.tonal(
                onPressed: () => presenter.submitExerciseBAnswer(bucket),
                child: Text(bucket),
              ),
          ],
        ),
        _feedback(),
      ],
    );
  }

  Widget _buildExerciseC() {
    final question = presenter.exerciseCQuestion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Which word ends with '${question.targetEnding}'?",
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            FilledButton.tonal(
              onPressed: () => presenter.submitExerciseCAnswer(0),
              child: Text(question.leftWord),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () => presenter.submitExerciseCAnswer(1),
              child: Text(question.rightWord),
            ),
          ],
        ),
        _feedback(),
      ],
    );
  }

  Widget _feedback() {
    if (presenter.exerciseFeedback.isEmpty) {
      return const SizedBox.shrink();
    }
    final bool correct = presenter.exerciseCorrect ?? false;
    final Color bg =
        correct ? PanelPalette.leadingBase : PanelPalette.vowelBase;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        width: double.infinity,
        color: bg,
        padding: const EdgeInsets.all(6),
        child: Text(
          presenter.exerciseFeedback,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
