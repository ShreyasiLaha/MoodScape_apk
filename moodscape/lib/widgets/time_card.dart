import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/place.dart';

/// Time-of-day card for horizontal selector scroll.
class TimeCard extends StatefulWidget {
  const TimeCard({
    super.key,
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final TimeOfDaySlot slot;
  final bool selected;
  final VoidCallback onTap;

  static const double cardWidth = 168;

  @override
  State<TimeCard> createState() => _TimeCardState();
}

class _TimeCardState extends State<TimeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isLateNight = widget.slot == TimeOfDaySlot.lateNight;
    final gradient = switch (widget.slot) {
      TimeOfDaySlot.morning => [const Color(0xFFFFD088), AppColors.tertiaryFixedDim],
      TimeOfDaySlot.afternoon => [AppColors.surfaceVariant, AppColors.surfaceDim],
      TimeOfDaySlot.evening => [AppColors.primaryContainer, AppColors.primary],
      TimeOfDaySlot.lateNight => [Colors.black, Colors.black87],
    };
    final scale = _pressed
        ? AppAnimations.cardScalePressed
        : (widget.selected ? AppAnimations.cardScaleSelected : 1.0);

    return SizedBox(
      width: TimeCard.cardWidth,
      child: GestureDetector(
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
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.selected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: widget.selected ? AppShadows.cardSelected : AppShadows.card,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradient
                            .map((c) => c.withValues(alpha: isLateNight ? 0.85 : 0.22))
                            .toList(),
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.slot.icon,
                            color: isLateNight
                                ? Colors.white
                                : (widget.selected ? AppColors.primary : AppColors.outline),
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.slot.label.toUpperCase(),
                            style: AppTypography.labelCaps.copyWith(
                              color: isLateNight ? Colors.white : null,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.slot.timeRange,
                            style: AppTypography.labelCaps.copyWith(
                              color: isLateNight ? Colors.white70 : AppColors.outline,
                              fontSize: 8,
                              letterSpacing: 0.05,
                            ),
                          ),
                        ],
                      ),
                    ),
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
