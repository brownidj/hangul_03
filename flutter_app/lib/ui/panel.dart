import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.label,
    required this.color,
    this.labelStyle,
    this.onPrevious,
    this.onNext,
    this.isActive = true,
    this.onActivateChanged,
    this.glyphTopOffset = 18,
    this.showControls = true,
    this.showActivation = true,
    this.labelAlignment = Alignment.topCenter,
    this.labelTextAlign = TextAlign.center,
    this.labelPadding = EdgeInsets.zero,
    this.labelWidget,
    this.showAnchor = false,
    this.onAnchorPressed,
    this.anchorSelected = false,
    this.anchorEnabled = true,
  });

  final String label;
  final Color color;
  final TextStyle? labelStyle;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool isActive;
  final ValueChanged<bool>? onActivateChanged;
  final double glyphTopOffset;
  final bool showControls;
  final bool showActivation;
  final Alignment labelAlignment;
  final TextAlign labelTextAlign;
  final EdgeInsets labelPadding;
  final Widget? labelWidget;
  final bool showAnchor;
  final VoidCallback? onAnchorPressed;
  final bool anchorSelected;
  final bool anchorEnabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            top: glyphTopOffset,
            left: 0,
            right: 0,
            child: Align(
              alignment: labelAlignment,
              child: isActive
                  ? Padding(
                      padding: labelPadding,
                      child: labelWidget ??
                          Text(
                            label,
                            textAlign: labelTextAlign,
                            style: labelStyle ??
                                const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                          ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          if (showActivation)
            Positioned(
              top: 6,
              right: 6,
              child: IconButton(
                onPressed: onActivateChanged == null
                    ? null
                    : () => onActivateChanged?.call(!isActive),
                icon: Icon(
                  isActive
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ),
          if (showAnchor || (isActive && showControls))
            Positioned(
              top: 6,
              left: 6,
              child: Row(
                children: [
                  if (showAnchor)
                    IconButton(
                      onPressed:
                          anchorEnabled ? (onAnchorPressed ?? () {}) : null,
                      icon: const Icon(Icons.anchor),
                      isSelected: anchorSelected,
                      selectedIcon: const Icon(Icons.anchor),
                      iconSize: 18,
                      style: IconButton.styleFrom(
                        backgroundColor: anchorSelected
                            ? const Color(0xFF1F2937)
                            : const Color(0xFFF7F7F7),
                        foregroundColor: anchorSelected
                            ? Colors.white
                            : const Color(0xFF1F2937),
                        minimumSize: const Size(32, 32),
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                    ),
                  if (showAnchor && isActive && showControls)
                    const SizedBox(width: 8),
                  if (isActive && showControls) ...[
                    FilledButton(
                      onPressed: onPrevious ?? () {},
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF7F7F7),
                        foregroundColor: const Color(0xFF1F2937),
                        minimumSize: const Size(40, 32),
                        padding: EdgeInsets.zero,
                        shape: const StadiumBorder(),
                      ),
                      child: const Icon(Icons.chevron_left),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: onNext ?? () {},
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF7F7F7),
                        foregroundColor: const Color(0xFF1F2937),
                        minimumSize: const Size(40, 32),
                        padding: EdgeInsets.zero,
                        shape: const StadiumBorder(),
                      ),
                      child: const Icon(Icons.chevron_right),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
