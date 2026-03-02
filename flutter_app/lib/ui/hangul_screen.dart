import 'package:flutter/material.dart';

import 'layout_constants.dart';
import 'panel.dart';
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
  double _wpm = 120;

  void _updateWpm(double value) {
    setState(() {
      _wpm = value;
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Playback Speed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${_wpm.round()} wpm',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                Slider(
                  min: 40,
                  max: 160,
                  divisions: 3,
                  value: _wpm,
                  label: '${_wpm.round()}',
                  onChanged: (value) {
                    _updateWpm(value);
                    widget.presenter.setWpm(value.round());
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  '40   80   120   160',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: ListenableBuilder(
        listenable: widget.presenter,
        builder: (context, _) {
          if (widget.presenter.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.presenter.hasError) {
            return Center(
              child: Text(
                widget.presenter.errorMessage,
              ),
            );
          }

          return _buildContent(context);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final double panelWidth =
        MediaQuery.of(context).size.width - (LayoutConstants.pad * 2);
    final double panelHeight = panelWidth;
    final double innerWidth = panelWidth -
        (LayoutConstants.frameMargin * 2) -
        (LayoutConstants.border * 2);
    final double innerHeight = panelHeight -
        (LayoutConstants.frameMargin * 2) -
        (LayoutConstants.border * 2);
    final double availableHeight = innerHeight - LayoutConstants.gap;
    double topHeight = (availableHeight * 5 / 8) - 50;
    if (topHeight < 0) {
      topHeight = 0;
    }
    if (topHeight > availableHeight) {
      topHeight = availableHeight;
    }
    final double bottomHeight = availableHeight - topHeight;
    final double leftColumnHeight = topHeight;
    double leftTopHeight =
        (leftColumnHeight - LayoutConstants.gap) / 2;
    if (leftTopHeight < 0) {
      leftTopHeight = 0;
    }
    final double leftBottomHeight = leftTopHeight;

    final List<InlineSpan> pronunciationSpans = [];
    if (widget.presenter.consonantHintText.isNotEmpty) {
      pronunciationSpans.add(
        TextSpan(
          text: widget.presenter.consonantHintText,
          style: const TextStyle(
            color: Color(0xFF4C6A8C),
          ),
        ),
      );
    }
    if (widget.presenter.consonantHintText.isNotEmpty &&
        widget.presenter.vowelHintText.isNotEmpty) {
      pronunciationSpans.add(const TextSpan(text: '\n\n'));
    }
    if (widget.presenter.vowelHintText.isNotEmpty) {
      pronunciationSpans.add(
        TextSpan(
          text: widget.presenter.vowelHintText,
          style: const TextStyle(
            color: Color(0xFF4D7A5A),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(
        left: LayoutConstants.pad,
        right: LayoutConstants.pad,
        top: 20,
        bottom: LayoutConstants.pad,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: panelWidth,
              height: panelHeight,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                border: Border.all(
                  color: const Color(0xFF1A1A1A),
                  width: LayoutConstants.border,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(LayoutConstants.frameMargin),
                child: Column(
                  children: [
                    SizedBox(
                      height: topHeight,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                SizedBox(
                                  height: leftTopHeight,
                                  child: Panel(
                                    label: widget.presenter.consonantGlyph,
                                    labelStyle: const TextStyle(
                                      fontSize: 140,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                    color: const Color(0xFFDCE8F2),
                                    onPrevious:
                                        widget.presenter.onPreviousConsonant,
                                    onNext: widget.presenter.onNextConsonant,
                                    isActive: widget.presenter.leadingActive,
                                    onActivateChanged:
                                        widget.presenter.setLeadingActive,
                                    showActivation: false,
                                    glyphTopOffset: 18,
                                  ),
                                ),
                                const SizedBox(height: LayoutConstants.gap),
                                SizedBox(
                                  height: leftBottomHeight,
                                  child: Panel(
                                    label:
                                        widget.presenter.horizontalVowelGlyph,
                                    labelStyle: const TextStyle(
                                      fontSize: 140,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                    color: const Color(0xFFE6F2DC),
                                    onPrevious: widget
                                        .presenter.onPreviousHorizontalVowel,
                                    onNext:
                                        widget.presenter.onNextHorizontalVowel,
                                    isActive:
                                        widget.presenter.horizontalVowelActive,
                                    onActivateChanged:
                                        widget.presenter.setHorizontalVowelActive,
                                    showControls: false,
                                    showActivation: false,
                                    glyphTopOffset: -12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: LayoutConstants.gap),
                          Expanded(
                            child: Column(
                              children: [
                                SizedBox(
                                  height: leftTopHeight,
                                  child: Panel(
                                    label: widget.presenter.verticalVowelGlyph,
                                    labelStyle: const TextStyle(
                                      fontSize: 140,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                    color: const Color(0xFFE6F2DC),
                                    onPrevious: widget
                                        .presenter.onPreviousVerticalVowel,
                                    onNext: widget.presenter.onNextVerticalVowel,
                                    isActive:
                                        widget.presenter.verticalVowelActive,
                                    onActivateChanged:
                                        widget.presenter.setVerticalVowelActive,
                                    showControls: false,
                                    showActivation: false,
                                    glyphTopOffset: 18,
                                  ),
                                ),
                                const SizedBox(height: LayoutConstants.gap),
                                SizedBox(
                                  height: leftBottomHeight,
                                  child: Panel(
                                    label: widget.presenter.hangulGlyph,
                                    labelStyle: const TextStyle(
                                      fontSize: 140,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                    color: Colors.white,
                                    isActive: true,
                                    showActivation: false,
                                    showControls: false,
                                    glyphTopOffset: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: LayoutConstants.gap),
                    SizedBox(
                      height: bottomHeight,
                      child: Row(
                        children: [
                          Expanded(
                            child: Panel(
                              label: 'Terminating Consonant',
                              labelStyle: const TextStyle(
                                fontSize: 140,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A),
                              ),
                              color: const Color(0xFFF2E6DC),
                              isActive: widget.presenter.terminatingActive,
                              onActivateChanged:
                                  widget.presenter.setTerminatingActive,
                              showActivation: false,
                              glyphTopOffset: 18,
                            ),
                          ),
                          const SizedBox(width: LayoutConstants.gap),
                          Expanded(
                            child: Panel(
                              label: '',
                              labelStyle: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A1A),
                              ),
                              color: Colors.white,
                              isActive: true,
                              showActivation: false,
                              showControls: false,
                              labelAlignment: Alignment.topLeft,
                              labelTextAlign: TextAlign.left,
                              labelPadding:
                                  const EdgeInsets.only(left: 12, right: 12),
                              labelWidget: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  children: pronunciationSpans,
                                ),
                              ),
                              glyphTopOffset: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton(
                  onPressed: widget.presenter.onPreviousStage1,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF7F7F7),
                    foregroundColor: const Color(0xFF1A1A1A),
                    minimumSize: const Size(48, 40),
                    padding: EdgeInsets.zero,
                    shape: const StadiumBorder(),
                  ),
                  child: const Icon(Icons.chevron_left),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: widget.presenter.playEnabled
                      ? widget.presenter.onPlayTapped
                      : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: widget.presenter.onNextStage1,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF7F7F7),
                    foregroundColor: const Color(0xFF1A1A1A),
                    minimumSize: const Size(48, 40),
                    padding: EdgeInsets.zero,
                    shape: const StadiumBorder(),
                  ),
                  child: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
