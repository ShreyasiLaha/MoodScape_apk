import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/design_assets.dart';
import '../theme/app_colors.dart';

/// Four minimalist mood icons in a horizontal sprite (Stitch export).
class MoodIconSprite extends StatelessWidget {
  const MoodIconSprite({super.key, required this.index});

  /// 0 Calm, 1 Energetic, 2 Secretive, 3 Social
  final int index;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: 48,
        height: 48,
        child: OverflowBox(
          maxWidth: 192,
          alignment: Alignment(-index * 0.5, 0),
          child: CachedNetworkImage(
            imageUrl: DesignAssets.moodIconsSprite,
            width: 192,
            height: 48,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppColors.surfaceContainer),
            errorWidget: (_, __, ___) => Icon(
              _fallbackIcon(index),
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  IconData _fallbackIcon(int i) {
    return switch (i) {
      0 => Icons.spa_outlined,
      1 => Icons.bolt_outlined,
      2 => Icons.visibility_off_outlined,
      _ => Icons.groups_outlined,
    };
  }
}
