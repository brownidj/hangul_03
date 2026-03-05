import 'package:flutter/material.dart';

import 'hangul_panels_layout.dart';
import 'presenters/hangul_presenter.dart';

class HangulPanels extends StatelessWidget {
  const HangulPanels({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: presenter,
      builder: (context, _) {
        if (presenter.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (presenter.hasError) {
          return Center(
            child: Text(
              presenter.errorMessage,
            ),
          );
        }

        return HangulPanelsLayout(presenter: presenter);
      },
    );
  }
}
