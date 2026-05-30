import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/place.dart';
import 'stitch_selection_card.dart';

/// Companion chip for horizontal selector scroll.
class CompanionCard extends StatelessWidget {
  const CompanionCard({
    super.key,
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final CompanionType type;
  final bool selected;
  final VoidCallback onTap;

  static const double cardWidth = 108;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cardWidth,
      child: StitchSelectionCard(
        selected: selected,
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        selectedColor: AppColors.primaryFixed,
        unselectedColor: AppColors.surfaceContainerLowest,
        selectedBorderColor: AppColors.primary,
        unselectedBorderColor: AppColors.cardBorder,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              type.icon,
              color: selected ? AppColors.primary : AppColors.outline,
            ),
            const SizedBox(height: 8),
            Text(
              type.chipLabel,
              textAlign: TextAlign.center,
              style: AppTypography.labelCaps.copyWith(
                color: selected ? AppColors.primary : null,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
