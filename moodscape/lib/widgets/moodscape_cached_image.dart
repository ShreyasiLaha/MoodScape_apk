import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Lazy-loaded network image with decode-size hints for memory efficiency.
class MoodscapeCachedImage extends StatelessWidget {
  const MoodscapeCachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.memCacheWidth,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.placeholderColor,
    this.errorIcon = Icons.image_outlined,
  });

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? memCacheWidth;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final Color? placeholderColor;
  final IconData errorIcon;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeWidth = memCacheWidth ??
        (width != null ? (width! * dpr).round().clamp(64, 1200) : null);

    Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      memCacheWidth: decodeWidth,
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 100),
      placeholder: (_, __) => ColoredBox(
        color: placeholderColor ?? AppColors.surfaceContainer,
      ),
      errorWidget: (_, __, ___) => ColoredBox(
        color: AppColors.surfaceContainerLow,
        child: Icon(errorIcon, color: AppColors.outline),
      ),
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
