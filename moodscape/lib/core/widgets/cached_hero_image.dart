import 'package:flutter/material.dart';

import '../../widgets/moodscape_cached_image.dart';
import '../theme/app_colors.dart';

class CachedHeroImage extends StatelessWidget {
  const CachedHeroImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.memCacheWidth = 960,
  });

  final String url;
  final BoxFit fit;
  final Alignment alignment;
  final int memCacheWidth;

  @override
  Widget build(BuildContext context) {
    return MoodscapeCachedImage(
      imageUrl: url,
      fit: fit,
      alignment: alignment,
      memCacheWidth: memCacheWidth,
      placeholderColor: AppColors.primaryContainer,
      errorIcon: Icons.landscape,
    );
  }
}
