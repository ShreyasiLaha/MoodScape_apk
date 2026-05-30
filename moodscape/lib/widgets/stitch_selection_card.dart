import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Wraps selector chips with Stitch `interactive-card` scale + elevation animation.
class StitchSelectionCard extends StatefulWidget {
  const StitchSelectionCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.borderRadius,
    this.padding,
    this.selectedColor,
    this.unselectedColor,
    this.selectedBorderColor,
    this.unselectedBorderColor,
    this.selectedBorderWidth = 2,
    this.unselectedBorderWidth = 1,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedBorderColor;
  final Color? unselectedBorderColor;
  final double selectedBorderWidth;
  final double unselectedBorderWidth;

  @override
  State<StitchSelectionCard> createState() => _StitchSelectionCardState();
}

class _StitchSelectionCardState extends State<StitchSelectionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(AppSpacing.cardRadius);
    final scale = _pressed
        ? AppAnimations.cardScalePressed
        : (widget.selected ? AppAnimations.cardScaleSelected : 1.0);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: AppAnimations.medium,
        curve: AppAnimations.interactiveCardCurve,
        child: AnimatedContainer(
          duration: AppAnimations.medium,
          curve: AppAnimations.interactiveCardCurve,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.selected
                ? (widget.selectedColor ?? AppColors.moodActiveBg)
                : (widget.unselectedColor ?? AppColors.surfaceContainerLowest),
            borderRadius: radius,
            border: Border.all(
              color: widget.selected
                  ? (widget.selectedBorderColor ?? AppColors.primary)
                  : (widget.unselectedBorderColor ?? AppColors.cardBorder),
              width: widget.selected ? widget.selectedBorderWidth : widget.unselectedBorderWidth,
            ),
            boxShadow: widget.selected ? AppShadows.cardSelected : AppShadows.card,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
