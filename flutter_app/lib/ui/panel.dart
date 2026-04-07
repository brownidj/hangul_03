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
    this.anchorTooltipMessage,
    this.centerLabelVertically = false,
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
  final String? anchorTooltipMessage;
  final bool centerLabelVertically;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Stack(
        children: [
          if (centerLabelVertically)
            Positioned.fill(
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
            )
          else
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
                    _AnchorIconButton(
                      onPressed:
                          anchorEnabled ? (onAnchorPressed ?? () {}) : null,
                      selected: anchorSelected,
                      tooltipMessage: anchorTooltipMessage,
                    ),
                ],
              ),
            ),
          if (isActive && showControls)
            Positioned(
              top: 6,
              right: 6,
              child: Row(
                children: [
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
              ),
            ),
        ],
      ),
    );
  }
}

class _AnchorIconButton extends StatelessWidget {
  const _AnchorIconButton({
    required this.onPressed,
    required this.selected,
    this.tooltipMessage,
  });

  final VoidCallback? onPressed;
  final bool selected;
  final String? tooltipMessage;

  @override
  Widget build(BuildContext context) {
    final Widget button = IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.anchor),
      isSelected: selected,
      selectedIcon: const Icon(Icons.anchor),
      iconSize: 18,
      style: IconButton.styleFrom(
        backgroundColor:
            selected ? const Color(0xFF1F2937) : const Color(0xFFF7F7F7),
        foregroundColor: selected ? Colors.white : const Color(0xFF1F2937),
        minimumSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        shape: const CircleBorder(),
      ),
    );
    if (tooltipMessage == null || tooltipMessage!.isEmpty) {
      return button;
    }
    return Tooltip(
      message: tooltipMessage!,
      triggerMode: TooltipTriggerMode.longPress,
      showDuration: const Duration(seconds: 10),
      child: button,
    );
  }
}
