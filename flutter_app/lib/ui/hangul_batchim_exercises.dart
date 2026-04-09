import 'package:flutter/material.dart';

import 'panel_palette.dart';
import 'presenters/hangul_presenter.dart';

class HangulBatchimExercises extends StatelessWidget {
  const HangulBatchimExercises({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    if (!presenter.isBatchimStage) {
      return const Text(
        'Exercises are available in Batchim basics stages.',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      );
    }

    if (presenter.batchimActivityMode == BatchimActivityMode.learn) {
      return const Text(
        'Select A, B, or C from the Batchim activity menu to start an exercise.',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      );
    }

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
              onPressed: presenter.previousBatchimExerciseItem,
              child: const Text('<'),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: presenter.nextBatchimExerciseItem,
              child: const Text('>'),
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
        Row(
          children: [
            Expanded(
              child: Text(
                question.words.join('  /  '),
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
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
