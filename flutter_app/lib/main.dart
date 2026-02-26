import 'package:flutter/material.dart';

void main() {
  runApp(const HangulApp());
}

class HangulApp extends StatelessWidget {
  const HangulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hangul_02',
      debugShowCheckedModeBanner: false,
      home: const HangulHome(),
    );
  }
}

class HangulHome extends StatelessWidget {
  const HangulHome({super.key});

  static const double baseW = 1488;
  static const double baseH = 2266;
  static const double scale = 0.4;
  static const double pad = 10;
  static const double border = 2;
  static const double gap = 8;
  static const double frameMargin = 8;

  @override
  Widget build(BuildContext context) {
    final double squareSize = baseW * scale;
    final double innerSize = squareSize - (frameMargin * 2);
    final double availableHeight = innerSize - gap;
    final double topHeight = (availableHeight * 5) / 8;
    final double bottomHeight = availableHeight - topHeight;
    final double topRowWidth = innerSize - gap;
    final double leadingWidth = topRowWidth / 2;
    final double vowelWidth = topRowWidth - leadingWidth;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(pad),
        child: Align(
          alignment: Alignment.topLeft,
          child: Container(
            width: squareSize,
            height: squareSize,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              border: Border.all(color: const Color(0xFF1A1A1A), width: border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(frameMargin),
              child: Column(
                children: [
                  SizedBox(
                    height: topHeight,
                    child: Row(
                      children: [
                        _Panel(
                          width: leadingWidth,
                          height: topHeight,
                          label: 'Leading Consonant',
                          color: const Color(0xFFDCE8F2),
                        ),
                        const SizedBox(width: gap),
                        _Panel(
                          width: vowelWidth,
                          height: topHeight,
                          label: 'Vowel',
                          color: const Color(0xFFE6F2DC),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: gap),
                  _Panel(
                    width: innerSize,
                    height: bottomHeight,
                    label: 'Terminating Consonant',
                    color: const Color(0xFFF2E6DC),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.width,
    required this.height,
    required this.label,
    required this.color,
  });

  final double width;
  final double height;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: const Color(0xFF1A1A1A), width: 2),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ),
      ),
    );
  }
}
