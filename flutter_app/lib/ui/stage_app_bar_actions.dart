import 'package:flutter/material.dart';

import 'presenters/hangul_presenter.dart';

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
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: presenter.stagePreviousEnabled
                    ? presenter.onPreviousStage
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF7F7F7),
                  foregroundColor: const Color(0xFF1F2937),
                  minimumSize: const Size(32, 28),
                  padding: EdgeInsets.zero,
                  shape: const StadiumBorder(),
                ),
                child: const Icon(Icons.chevron_left, size: 18),
              ),
              const SizedBox(width: 6),
              Text(
                presenter.stageName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(width: 6),
              FilledButton(
                onPressed:
                    presenter.stageNextEnabled ? presenter.onNextStage : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF7F7F7),
                  foregroundColor: const Color(0xFF1F2937),
                  minimumSize: const Size(32, 28),
                  padding: EdgeInsets.zero,
                  shape: const StadiumBorder(),
                ),
                child: const Icon(Icons.chevron_right, size: 18),
              ),
            ],
          ),
        );
      },
    );
  }
}
