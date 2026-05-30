import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/place.dart';
import 'favorite_heart_button.dart';
import 'moodscape_cached_image.dart';

enum PlaceCardLayout { grid, list }

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.bookmarked,
    required this.onBookmark,
    required this.onTap,
    this.layout = PlaceCardLayout.grid,
  });

  final Place place;
  final bool bookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onTap;
  final PlaceCardLayout layout;

  @override
  Widget build(BuildContext context) {
    return layout == PlaceCardLayout.grid ? _buildGridCard() : _buildListCard();
  }

  Widget _buildGridCard() {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.cardBorder),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ImageHeader(place: place, bookmarked: bookmarked, onBookmark: onBookmark, height: 180),
              _CardBody(place: place, compact: false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListCard() {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.cardBorder),
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(15)),
                child: SizedBox(
                  width: 108,
                  height: 108,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _placeImage(),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: FavoriteHeartButton(
                          isFavorite: bookmarked,
                          onToggle: onBookmark,
                          size: 18,
                          lightBackground: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: _CardBody(place: place, compact: true)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeImage() {
    return MoodscapeCachedImage(
      imageUrl: place.imageUrl,
      fit: BoxFit.cover,
      memCacheWidth: 216,
      errorIcon: Icons.image_outlined,
    );
  }
}

class _ImageHeader extends StatelessWidget {
  const _ImageHeader({
    required this.place,
    required this.bookmarked,
    required this.onBookmark,
    required this.height,
  });

  final Place place;
  final bool bookmarked;
  final VoidCallback onBookmark;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MoodscapeCachedImage(
            imageUrl: place.imageUrl,
            fit: BoxFit.cover,
            memCacheWidth: 480,
            errorIcon: Icons.landscape_outlined,
          ),
          Positioned(
            top: 12,
            left: 12,
            child: _CategoryBadge(label: place.tag),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: FavoriteHeartButton(
              isFavorite: bookmarked,
              onToggle: onBookmark,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary, fontSize: 10),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({required this.place, required this.compact});

  final Place place;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(compact ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: AppTypography.headlineSm.copyWith(fontSize: compact ? 18 : null),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (compact) ...[
                      const SizedBox(height: 4),
                      Text(
                        place.tag,
                        style: AppTypography.labelCaps.copyWith(
                          fontSize: 9,
                          color: AppColors.tertiaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _RatingBadge(rating: place.rating),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 8),
            Text(
              place.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ],
          SizedBox(height: compact ? 8 : 12),
          Row(
            children: [
              Icon(Icons.near_me, size: 14, color: AppColors.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                place.distanceLabel,
                style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              ),
              const Spacer(),
              Text(
                'DETAILS',
                style: AppTypography.labelCaps.copyWith(color: AppColors.primary, fontSize: 10),
              ),
              Icon(Icons.arrow_forward, size: 14, color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star, size: 16, color: AppColors.tertiaryContainer),
        Text(' ${rating.toStringAsFixed(1)}', style: AppTypography.bodyMd),
      ],
    );
  }
}
