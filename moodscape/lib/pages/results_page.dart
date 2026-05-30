import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';

import '../app/responsive.dart';
import '../app/theme.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import '../widgets/offline_banner.dart';
import '../widgets/place_card.dart';
import '../widgets/place_detail_panel.dart';
import '../widgets/results_empty_state.dart';
import '../widgets/results_map_section.dart';
import '../widgets/results_shimmer.dart';
import '../utils/constants.dart';
import '../widgets/shared_ui.dart';

class ResultsPage extends StatefulWidget {
  const ResultsPage({
    super.key,
    required this.onBack,
    required this.onNav,
    required this.onSos,
    required this.onResetFilters,
  });

  final VoidCallback onBack;
  final ValueChanged<NavTab> onNav;
  final VoidCallback onSos;
  final VoidCallback onResetFilters;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _mapController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _syncSearchFieldFromState(AppState state) {
    final query = state.resultsSearchQuery;
    if (_searchFocusNode.hasFocus) return;
    if (_searchController.text == query) return;
    _searchController.text = query;
  }

  void _onSearchChanged(String value, AppState state) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: AppConstants.resultsSearchDebounceMs),
      () {
        if (!mounted) return;
        state.setResultsSearch(value);
      },
    );
  }

  void _clearSearch(AppState state) {
    _searchDebounce?.cancel();
    _searchController.clear();
    state.clearResultsSearch();
  }

  void _openPlace(BuildContext context, Place place, ResponsiveData layout) {
    final state = context.read<AppState>();
    state.recordPlaceVisit(place.id);
    state.selectResultPlace(place);
    try {
      _mapController.move(place.coordinate, _mapController.camera.zoom);
    } catch (_) {
      // Map may not be laid out yet (e.g. first frame on web).
    }

    if (layout.useBottomSheet) {
      PlaceDetailPanel.showMobile(context, place).whenComplete(state.clearResultSelection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final layout = context.responsive;
    final selected = state.selectedResultPlace;

    _syncSearchFieldFromState(state);

    final mapSection = ResultsMapSection(
      mapController: _mapController,
      center: state.mapCenter,
      places: state.filteredPlaces,
      selectedPlaceId: selected?.id,
      onPlaceTap: (p) => _openPlace(context, p, layout),
      placesCountLabel: '${state.filteredPlaces.length} PLACES NEARBY'.toUpperCase(),
      expand: layout.useSplitView,
    );

    final resultsBody = _ResultsBody(
      state: state,
      layout: layout,
      onPlaceTap: (p) => _openPlace(context, p, layout),
      onReset: () {
        state.resetResultsFilters();
        widget.onResetFilters();
      },
      onClearSearch: () => _clearSearch(state),
      onRetryDiscovery: state.retryDiscoverPlaces,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              children: [
                _ResultsAppBar(
                  searchController: _searchController,
                  searchFocusNode: _searchFocusNode,
                  onSearchChanged: (v) => _onSearchChanged(v, state),
                  onClearSearch: () => _clearSearch(state),
                  onBack: widget.onBack,
                  onSos: widget.onSos,
                ),
                if (state.showingOfflineResults) const OfflineBanner(),
                if (layout.useSplitView)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 2, child: mapSection),
                        Expanded(flex: 3, child: resultsBody),
                      ],
                    ),
                  )
                else ...[
                  mapSection,
                  Expanded(child: resultsBody),
                ],
              ],
            ),
          ),
          if (layout.useSidePanel && selected != null)
            PlaceDetailPanel.sidePanel(
              place: selected,
              onClose: state.clearResultSelection,
              width: layout.detailPanelWidth,
            ),
        ],
      ),
      bottomNavigationBar: layout.showBottomNav
          ? MoodscapeBottomNav(current: NavTab.explore, onTab: widget.onNav)
          : null,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: layout.showBottomNav ? 72 : 16),
        child: SosFab(onPressed: widget.onSos),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _ResultsAppBar extends StatefulWidget implements PreferredSizeWidget {
  const _ResultsAppBar({
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onBack,
    required this.onSos,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onBack;
  final VoidCallback onSos;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  State<_ResultsAppBar> createState() => _ResultsAppBarState();
}

class _ResultsAppBarState extends State<_ResultsAppBar> {
  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant _ResultsAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchController != widget.searchController) {
      oldWidget.searchController.removeListener(_onTextChanged);
      widget.searchController.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.85),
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
                Text('Results', style: AppTypography.headlineMd.copyWith(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: widget.searchController,
                    focusNode: widget.searchFocusNode,
                    onChanged: widget.onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Filter by name, category, or address…',
                      hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.outline),
                      prefixIcon: Icon(Icons.search, color: AppColors.onSurfaceVariant.withValues(alpha: 0.6)),
                      suffixIcon: widget.searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close, color: AppColors.onSurfaceVariant.withValues(alpha: 0.7)),
                              tooltip: 'Clear filter',
                              onPressed: widget.onClearSearch,
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      isDense: true,
                    ),
                  ),
                ),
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
    );
  }
}

class _ResultsBody extends StatelessWidget {
  const _ResultsBody({
    required this.state,
    required this.layout,
    required this.onPlaceTap,
    required this.onReset,
    required this.onClearSearch,
    required this.onRetryDiscovery,
  });

  final AppState state;
  final ResponsiveData layout;
  final ValueChanged<Place> onPlaceTap;
  final VoidCallback onReset;
  final VoidCallback onClearSearch;
  final VoidCallback onRetryDiscovery;

  @override
  Widget build(BuildContext context) {
    final horizontal = layout.horizontalPadding;
    final top = layout.useSplitView ? 16.0 : 24.0;

    return CustomScrollView(
      scrollCacheExtent: AppConstants.listScrollCacheExtent,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, top, horizontal, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(child: Text(state.resultsHeadline, style: AppTypography.headlineSm)),
                Text(
                  '${state.filteredPlaces.length} results found',
                  style: AppTypography.bodyMd.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        if (state.discoveryError != null && !state.isLoading) ...[
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: DiscoveryErrorBanner(
                message: state.discoveryError!,
                isRetrying: state.isDiscoveryRetrying,
                onRetry: onRetryDiscovery,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
        if (state.isLoading)
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: ResultsShimmer(columns: layout.placeGridColumns),
            ),
          )
        else if (state.filteredPlaces.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: ResultsEmptyState(
                  onReset: onReset,
                  isSearchFilter: state.resultsSearchQuery.trim().isNotEmpty,
                  onClearSearch: onClearSearch,
                ),
              ),
            ),
          )
        else if (layout.useGridLayout)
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
                  final place = state.filteredPlaces[index];
                  return PlaceCard(
                    key: ValueKey(place.id),
                    place: place,
                    layout: PlaceCardLayout.grid,
                    bookmarked: state.isFavorite(place.id),
                    onBookmark: () => state.toggleFavorite(place.id),
                    onTap: () => onPlaceTap(place),
                  );
                },
                childCount: state.filteredPlaces.length,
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
                  final place = state.filteredPlaces[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: PlaceCard(
                      key: ValueKey(place.id),
                      place: place,
                      layout: PlaceCardLayout.list,
                      bookmarked: state.isFavorite(place.id),
                      onBookmark: () => state.toggleFavorite(place.id),
                      onTap: () => onPlaceTap(place),
                    ),
                  );
                },
                childCount: state.filteredPlaces.length,
                addRepaintBoundaries: true,
              ),
            ),
          ),
      ],
    );
  }
}
