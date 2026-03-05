import 'package:flutter/material.dart';

import 'hangul_panels.dart';
import 'settings_drawer.dart';
import 'stage_app_bar_actions.dart';
import 'presenters/hangul_presenter.dart';

class HangulScreen extends StatefulWidget {
  const HangulScreen({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  State<HangulScreen> createState() => _HangulScreenState();
}

class _HangulScreenState extends State<HangulScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F2937)),
        actions: [
          StageAppBarActions(presenter: widget.presenter),
        ],
      ),
      drawer: SettingsDrawer(presenter: widget.presenter),
      backgroundColor: const Color(0xFFFFFDF9),
      body: HangulPanels(presenter: widget.presenter),
    );
  }
}
