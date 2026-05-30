import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';

import '../app/theme.dart';
import '../models/place.dart';
import '../services/map_tile_cache.dart';
import '../utils/constants.dart';
import 'place_map_marker.dart';
import 'pulsing_user_marker.dart';
import 'shared_ui.dart';

/// Stitch results map: 300px OSM map, pulsing user pin, clustered place markers.
class ResultsMapSection extends StatelessWidget {
  const ResultsMapSection({
    super.key,
    required this.mapController,
    required this.center,
    required this.places,
    this.selectedPlaceId,
    required this.onPlaceTap,
    required this.placesCountLabel,
    this.expand = false,
  });

  static const double height = 300;

  final MapController mapController;
  final LatLng center;
  final List<Place> places;
  final String? selectedPlaceId;
  final ValueChanged<Place> onPlaceTap;
  final String placesCountLabel;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final placeMarkers = places
        .map(
          (place) => Marker(
            point: place.coordinate,
            width: 48,
            height: 56,
            child: GestureDetector(
              onTap: () => onPlaceTap(place),
              child: PlaceMapMarker(
                selected: place.id == selectedPlaceId,
                category: place.tag,
              ),
            ),
          ),
        )
        .toList();

    final map = Stack(
      children: [
        FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 13,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.osmTileUrlTemplate,
                userAgentPackageName: AppConstants.osmTileUserAgent,
                tileProvider: MapTileCache.provider,
              ),
              if (placeMarkers.isNotEmpty)
                MarkerClusterLayerWidget(
                  options: MarkerClusterLayerOptions(
                    maxClusterRadius: 50,
                    size: const Size(44, 44),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(48),
                    markers: placeMarkers,
                    builder: (context, clusterMarkers) {
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.tertiaryContainer, width: 2),
                          boxShadow: AppShadows.card,
                        ),
                        child: Center(
                          child: Text(
                            '${clusterMarkers.length}',
                            style: AppTypography.labelCaps.copyWith(
                              color: AppColors.onPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    child: const PulsingUserMarker(),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 80,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surface.withValues(alpha: 0),
                    AppColors.surface,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: GlassPanel(
                borderRadius: BorderRadius.circular(999),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.filter_list, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      placesCountLabel,
                      style: AppTypography.labelCaps.copyWith(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
    );

    if (expand) {
      return SizedBox(width: double.infinity, child: map);
    }
    return SizedBox(height: height, width: double.infinity, child: map);
  }
}
