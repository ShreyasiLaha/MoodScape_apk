import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/location_data.dart';
import '../providers/app_state.dart';

/// Location search + GPS picker with debounced Nominatim search (500ms).
class LocationPicker extends StatefulWidget {
  const LocationPicker({super.key});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  String? _syncedLocationName;
  String? _trackedLocKey;
  bool _chipDismissed = false;
  bool _showSearchOverlay = false;
  Timer? _hideOverlayTimer;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _hideOverlayTimer?.cancel();
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _hideOverlayTimer?.cancel();
      setState(() => _showSearchOverlay = true);
    } else {
      _scheduleHideOverlay();
    }
  }

  void _scheduleHideOverlay() {
    _hideOverlayTimer?.cancel();
    _hideOverlayTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted || _focusNode.hasFocus) return;
      setState(() => _showSearchOverlay = false);
    });
  }

  void _syncFieldFromSelection(AppState state) {
    if (_focusNode.hasFocus) return;

    if (!state.hasValidLocation) {
      if (_syncedLocationName != null) {
        _syncedLocationName = null;
        if (_controller.text.isNotEmpty) {
          _controller.clear();
        }
      }
      return;
    }

    final name = state.location.shortLabel;
    if (_syncedLocationName == name) return;
    _syncedLocationName = name;
    _controller.text = name;
  }

  void _onQueryChanged(String value, AppState state) {
    state.clearLocationError();
    state.scheduleLocationSearch(value);
  }

  void _onGpsPressed(AppState state) {
    _focusNode.unfocus();
    state.cancelPendingLocationSearch();
    state.clearLocationSearch();
    state.refreshLocationFromGps();
  }

  void _onResultTap(LocationData result, AppState state) {
    _hideOverlayTimer?.cancel();
    state.cancelPendingLocationSearch();
    state.selectLocationSearchResult(result);
    _syncedLocationName = result.shortLabel;
    _controller.text = result.shortLabel;
    _chipDismissed = false;
    setState(() => _showSearchOverlay = false);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _syncFieldFromSelection(state);

    final selected = state.location;
    final locKey = '${selected.latitude},${selected.longitude}';
    if (_trackedLocKey != locKey) {
      _trackedLocKey = locKey;
      _chipDismissed = false;
    }
    final hasDropdownContent =
        state.locationSearchResults.isNotEmpty || state.isSearchingLocation;
    final showResults = _showSearchOverlay && hasDropdownContent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Where does the fog lead?', style: AppTypography.headlineSm),
        const SizedBox(height: 12),
        if (!_chipDismissed && state.hasValidLocation) ...[
          _SelectedLocationChip(
            location: selected,
            onClear: () {
              setState(() => _chipDismissed = true);
              state.clearSelectedLocation();
              state.clearLocationError();
              _controller.clear();
              _syncedLocationName = null;
              _focusNode.requestFocus();
            },
          ),
          const SizedBox(height: 12),
        ],
        Column(
          children: [
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              style: AppTypography.bodyLg,
              textInputAction: TextInputAction.search,
              onTap: () {
                _hideOverlayTimer?.cancel();
                setState(() => _showSearchOverlay = true);
              },
              decoration: InputDecoration(
                hintText: state.hasValidLocation
                    ? 'Search city or place…'
                    : 'Search city or place (e.g. Seattle)…',
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.outline,
                  ),
                  suffixIcon: _GpsSuffixButton(
                    isLoading: state.isLocating,
                    onPressed: state.isLocating ? null : () => _onGpsPressed(state),
                  ),
                ),
                onChanged: (v) => _onQueryChanged(v, state),
              onSubmitted: (v) async {
                _hideOverlayTimer?.cancel();
                state.cancelPendingLocationSearch();
                if (state.locationSearchResults.length == 1) {
                  _onResultTap(state.locationSearchResults.first, state);
                  return;
                }
                await state.setLocationQuery(v);
                if (!mounted) return;
                if (state.hasValidLocation) {
                  _syncedLocationName = state.location.shortLabel;
                  _controller.text = state.location.shortLabel;
                  _chipDismissed = false;
                  setState(() => _showSearchOverlay = false);
                  _focusNode.unfocus();
                }
              },
            ),
            if (showResults)
              _SearchResultsList(
                isLoading: state.isSearchingLocation,
                results: state.locationSearchResults,
                onSelect: (r) => _onResultTap(r, state),
              ),
          ],
        ),
        if (state.locationError != null) ...[
          const SizedBox(height: 10),
          _LocationErrorBanner(
            message: state.locationError!,
            onDismiss: state.clearLocationError,
            onManualEntry: () {
              state.clearLocationError();
              _chipDismissed = true;
              _controller.clear();
              _syncedLocationName = null;
              _focusNode.requestFocus();
            },
          ),
        ],
      ],
    );
  }
}

class _GpsSuffixButton extends StatelessWidget {
  const _GpsSuffixButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return IconButton(
      icon: Icon(Icons.my_location, color: AppColors.primary),
      tooltip: 'Use current GPS location',
      onPressed: onPressed,
    );
  }
}

class _SelectedLocationChip extends StatelessWidget {
  const _SelectedLocationChip({
    required this.location,
    required this.onClear,
  });

  final LocationData location;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              location.isGps ? Icons.gps_fixed : Icons.place_outlined,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                location.shortLabel,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.close, size: 16, color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({
    required this.isLoading,
    required this.results,
    required this.onSelect,
  });

  final bool isLoading;
  final List<LocationData> results;
  final ValueChanged<LocationData> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.35)),
        boxShadow: AppShadows.card,
      ),
      constraints: const BoxConstraints(maxHeight: 220),
      child: isLoading && results.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          : NotificationListener<ScrollNotification>(
              onNotification: (_) => true,
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                primary: false,
                physics: const ClampingScrollPhysics(),
                itemCount: results.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: AppColors.outline.withValues(alpha: 0.2),
                ),
                itemBuilder: (context, index) {
                  final item = results[index];
                  return Material(
                    color: Colors.transparent,
                    child: Listener(
                      onPointerDown: (_) => onSelect(item),
                      child: InkWell(
                        onTap: () => onSelect(item),
                        child: ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.outline,
                            size: 20,
                          ),
                          title: Text(
                            item.shortLabel,
                            style: AppTypography.bodyMd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            item.displayName,
                            style: AppTypography.bodyMd.copyWith(
                              fontSize: 12,
                              color: AppColors.outline,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _LocationErrorBanner extends StatelessWidget {
  const _LocationErrorBanner({
    required this.message,
    required this.onDismiss,
    required this.onManualEntry,
  });

  final String message;
  final VoidCallback onDismiss;
  final VoidCallback onManualEntry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.error.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, size: 18, color: AppColors.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: AppTypography.bodyMd.copyWith(
                      fontSize: 12,
                      color: AppColors.error,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onDismiss,
                  child: Icon(Icons.close, size: 16, color: AppColors.error),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onManualEntry,
                icon: Icon(Icons.edit_location_alt_outlined, size: 16, color: AppColors.primary),
                label: Text(
                  'Enter location manually',
                  style: AppTypography.bodyMd.copyWith(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
