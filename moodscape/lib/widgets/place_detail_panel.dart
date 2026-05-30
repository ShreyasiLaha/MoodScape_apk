import 'package:flutter/material.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import '../utils/external_launcher.dart';
import '../utils/mood_mapper.dart';
import 'favorite_heart_button.dart';
import 'moodscape_cached_image.dart';

/// Opens place detail: bottom sheet on mobile, side panel on tablet+, right drawer on desktop.
class PlaceDetailPanel {
  static const double desktopWidth = 350;

  static Future<void> showMobile(BuildContext context, Place place) {
    return showMaterialModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      expand: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: true,
        initialChildSize: 0.92,
        minChildSize: 0.45,
        maxChildSize: 1,
        builder: (_, scrollController) => _PlaceDetailSheet(
          place: place,
          scrollController: scrollController,
        ),
      ),
    );
  }

  static Widget sidePanel({
    required Place place,
    required VoidCallback onClose,
    double width = desktopWidth,
  }) {
    return SizedBox(
      width: width,
      child: Material(
        elevation: 8,
        color: AppColors.surface,
        child: _PlaceDetailContent(
          place: place,
          onClose: onClose,
          showDragHandle: false,
        ),
      ),
    );
  }

  static Widget desktopDrawer({
    required Place place,
    required VoidCallback onClose,
    double width = desktopWidth,
  }) =>
      sidePanel(place: place, onClose: onClose, width: width);
}

class _PlaceDetailSheet extends StatelessWidget {
  const _PlaceDetailSheet({
    required this.place,
    required this.scrollController,
  });

  final Place place;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
      clipBehavior: Clip.antiAlias,
      color: AppColors.surface,
      child: _PlaceDetailContent(
        place: place,
        scrollController: scrollController,
        onClose: () => Navigator.pop(context),
        showDragHandle: true,
      ),
    );
  }
}

class _PlaceDetailContent extends StatelessWidget {
  const _PlaceDetailContent({
    required this.place,
    required this.onClose,
    this.scrollController,
    this.showDragHandle = true,
  });

  final Place place;
  final VoidCallback onClose;
  final ScrollController? scrollController;
  final bool showDragHandle;

  Future<void> _openDirections(BuildContext context) async {
    final ok = await openMapDirections(
      latitude: place.coordinate.latitude,
      longitude: place.coordinate.longitude,
      label: place.name,
    );
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Maps. Install Google Maps or try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bookmarked = state.isFavorite(place.id);
    final companionTip = MoodMapper.companionSuggestion(state.companion);
    final address = place.address ?? state.location.displayName;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (showDragHandle)
          Center(
            child: Container(
              width: 48,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.outlineVariant.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        SizedBox(
          height: 260,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MoodscapeCachedImage(
                imageUrl: place.imageUrl,
                fit: BoxFit.cover,
                memCacheWidth: 720,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  onPressed: onClose,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _CategoryBadge(label: place.tag),
              const SizedBox(height: 8),
              Text(place.name, style: AppTypography.displayLgMobile),
              const SizedBox(height: 8),
              SafetyRatingStars(rating: place.rating),
              const SizedBox(height: 16),
              Text(
                place.description,
                style: AppTypography.bodyLg.copyWith(color: AppColors.onSurfaceVariant, height: 1.6),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _InfoTile(icon: Icons.schedule, label: 'BEST TIME', value: place.bestTime)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.groups_outlined,
                      label: 'COMPANION',
                      value: state.companion.label,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _InfoTile(
                icon: Icons.tips_and_updates_outlined,
                label: 'COMPANION TIP',
                value: companionTip,
                fullWidth: true,
              ),
              const SizedBox(height: 20),
              Text(
                'EXPLORER TIPS',
                style: AppTypography.labelCaps.copyWith(color: AppColors.onSurfaceVariant, fontSize: 10),
              ),
              const SizedBox(height: 10),
              ...place.allTips.map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.eco_outlined, size: 16, color: AppColors.tertiaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(tip, style: AppTypography.bodyMd),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined, color: AppColors.tertiaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      address,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openDirections(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      icon: const Icon(Icons.directions),
                      label: Text(
                        'DIRECTIONS',
                        style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary, fontSize: 11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FavoriteHeartButton(
                    isFavorite: bookmarked,
                    onToggle: () => state.toggleFavorite(place.id),
                    size: 26,
                    lightBackground: false,
                    filledColor: AppColors.primary,
                    outlineColor: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  state.toggleFavorite(place.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        bookmarked ? 'Removed from journal' : 'Added to your journal',
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: BorderSide(color: AppColors.primary, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                icon: const Icon(Icons.edit_note),
                label: Text(
                  'ADD TO JOURNAL',
                  style: AppTypography.labelCaps.copyWith(color: AppColors.primary, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: AppTypography.labelCaps.copyWith(color: AppColors.tertiaryContainer, letterSpacing: 0.12),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.fullWidth = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.tertiaryContainer, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTypography.labelCaps.copyWith(color: AppColors.onSurfaceVariant, fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
        ],
      ),
    );
  }
}

class SafetyRatingStars extends StatelessWidget {
  const SafetyRatingStars({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final filled = (rating / 5 * 5).round().clamp(0, 5);
    return Row(
      children: [
        ...List.generate(5, (i) {
          return Icon(
            i < filled ? Icons.star : Icons.star_border,
            size: 20,
            color: AppColors.tertiaryContainer,
          );
        }),
        const SizedBox(width: 8),
        Text(
          '${rating.toStringAsFixed(1)} safety rating',
          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}
