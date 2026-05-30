import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/responsive.dart';
import '../app/theme.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import '../widgets/place_card.dart';
import '../widgets/place_detail_panel.dart';
import '../utils/constants.dart';
import '../widgets/shared_ui.dart';

/// Saved favorites view — separate from landing/results (Step 14).
class SavedPlacesPage extends StatefulWidget {
  const SavedPlacesPage({
    super.key,
    required this.onBack,
    required this.onExplore,
    required this.onSos,
  });

  final VoidCallback onBack;
  final VoidCallback onExplore;
  final VoidCallback onSos;

  @override
  State<SavedPlacesPage> createState() => _SavedPlacesPageState();
}

class _SavedPlacesPageState extends State<SavedPlacesPage> {
  Place? _selected;

  void _openPlace(Place place, ResponsiveData layout) {
    context.read<AppState>().recordPlaceVisit(place.id);
    if (layout.useBottomSheet) {
      PlaceDetailPanel.showMobile(context, place);
    } else {
      setState(() => _selected = place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final layout = context.responsive;
    final saved = state.savedPlaces;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              children: [
                Material(
                  color: AppColors.surface.withValues(alpha: 0.92),
                  child: SafeArea(
                    bottom: false,
                    child: SizedBox(
                      height: 64,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back, color: AppColors.primary),
                              onPressed: widget.onBack,
                            ),
                            Text('Saved Places', style: AppTypography.headlineMd.copyWith(fontSize: 22)),
                            const Spacer(),
                            IconButton(
                              icon: Icon(Icons.crisis_alert_outlined, color: AppColors.error),
                              tooltip: 'Emergency SOS',
                              onPressed: widget.onSos,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: saved.isEmpty
                      ? _EmptySaved(onExplore: widget.onExplore)
                      : _SavedPlacesList(
                          saved: saved,
                          layout: layout,
                          onPlaceTap: (p) => _openPlace(p, layout),
                          onToggleFavorite: state.toggleFavorite,
                        ),
                ),
              ],
            ),
          ),
          if (layout.useSidePanel && _selected != null)
            PlaceDetailPanel.sidePanel(
              place: _selected!,
              onClose: () => setState(() => _selected = null),
              width: layout.detailPanelWidth,
            ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: SosFab(onPressed: widget.onSos),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _SavedPlacesList extends StatelessWidget {
  const _SavedPlacesList({
    required this.saved,
    required this.layout,
    required this.onPlaceTap,
    required this.onToggleFavorite,
  });

  final List<Place> saved;
  final ResponsiveData layout;
  final ValueChanged<Place> onPlaceTap;
  final Future<void> Function(String placeId) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final horizontal = layout.horizontalPadding;

    return CustomScrollView(
      scrollCacheExtent: AppConstants.listScrollCacheExtent,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${saved.length} saved ${saved.length == 1 ? 'place' : 'places'}',
                  style: AppTypography.bodyMd.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Most recently visited first',
                  style: AppTypography.bodyMd.copyWith(
                    fontSize: 12,
                    color: AppColors.outline,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        if (layout.useGridLayout)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 32),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: layout.placeGridColumns,
                mainAxisSpacing: 24,
                crossAxisSpacing: 24,
                childAspectRatio: 0.68,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final place = saved[index];
                  return PlaceCard(
                    key: ValueKey(place.id),
                    place: place,
                    layout: PlaceCardLayout.grid,
                    bookmarked: true,
                    onBookmark: () => onToggleFavorite(place.id),
                    onTap: () => onPlaceTap(place),
                  );
                },
                childCount: saved.length,
                addRepaintBoundaries: true,
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final place = saved[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: PlaceCard(
                      key: ValueKey(place.id),
                      place: place,
                      layout: PlaceCardLayout.list,
                      bookmarked: true,
                      onBookmark: () => onToggleFavorite(place.id),
                      onTap: () => onPlaceTap(place),
                    ),
                  );
                },
                childCount: saved.length,
                addRepaintBoundaries: true,
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptySaved extends StatelessWidget {
  const _EmptySaved({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: AppColors.outline.withValues(alpha: 0.5)),
            const SizedBox(height: 24),
            Text('No saved places yet', style: AppTypography.headlineSm, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Tap the heart on any place to save it here for quick access.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: onExplore,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: Text(
                'START EXPLORING',
                style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
