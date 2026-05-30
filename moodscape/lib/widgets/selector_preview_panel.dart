import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../providers/app_state.dart';
import '../services/map_tile_cache.dart';
import '../utils/constants.dart';
import '../utils/mood_mapper.dart';
import 'moodscape_cached_image.dart';

/// Desktop right panel (60%): decorative map preview for current selection.
class SelectorPreviewPanel extends StatelessWidget {
  const SelectorPreviewPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final mood = state.selectedMoodType;
    final headline = mood != null
        ? MoodMapper.headline(mood)
        : 'Choose your resonance';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        border: Border(left: BorderSide(color: AppColors.outline.withValues(alpha: 0.15))),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: state.mapCenter,
              initialZoom: 11.5,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.osmTileUrlTemplate,
                userAgentPackageName: AppConstants.osmTileUserAgent,
                tileProvider: MapTileCache.provider,
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: state.mapCenter,
                    width: 44,
                    height: 44,
                    child: Icon(Icons.location_on, color: AppColors.tertiaryContainer, size: 40),
                  ),
                ],
              ),
            ],
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    AppColors.primary.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.white.withValues(alpha: 0.08),
                BlendMode.overlay,
              ),
              child: const MoodscapeCachedImage(
                imageUrl: AppConstants.discoveryMap,
                fit: BoxFit.cover,
                memCacheWidth: 800,
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.marginDesktop,
            right: AppSpacing.marginDesktop,
            bottom: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.location.shortLabel,
                  style: AppTypography.labelCaps.copyWith(
                    color: AppColors.primaryFixed,
                    letterSpacing: 0.12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  headline,
                  style: AppTypography.displayLg.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: 12),
                if (mood != null)
                  Text(
                    '${mood.emoji} ${mood.label} · ${state.companion.chipLabel} · ${state.timeSlot.chipLabel}',
                    style: AppTypography.bodyLg.copyWith(
                      color: AppColors.primaryFixed.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
