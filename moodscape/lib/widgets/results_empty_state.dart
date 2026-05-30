import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../utils/constants.dart';
import 'moodscape_cached_image.dart';

class ResultsEmptyState extends StatelessWidget {
  const ResultsEmptyState({
    super.key,
    required this.onReset,
    this.isSearchFilter = false,
    this.onClearSearch,
  });

  final VoidCallback onReset;
  final bool isSearchFilter;
  final VoidCallback? onClearSearch;

  @override
  Widget build(BuildContext context) {
    final title = isSearchFilter
        ? 'No matches for your search'
        : 'No hidden gems found';
    final subtitle = isSearchFilter
        ? 'Try a different name, category, or address.'
        : 'Try adjusting your mood or location.';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          if (!isSearchFilter)
            SizedBox(
              width: 200,
              height: 200,
              child: Opacity(
                opacity: 0.45,
                child: MoodscapeCachedImage(
                  imageUrl: AppConstants.resultsEmptyIllustration,
                  fit: BoxFit.contain,
                  memCacheWidth: 400,
                ),
              ),
            ),
          if (!isSearchFilter) const SizedBox(height: 24),
          if (isSearchFilter)
            Icon(Icons.search_off, size: 56, color: AppColors.outline.withValues(alpha: 0.5)),
          if (isSearchFilter) const SizedBox(height: 16),
          Text(title, style: AppTypography.headlineSm, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          if (isSearchFilter && onClearSearch != null)
            OutlinedButton(
              onPressed: onClearSearch,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                side: BorderSide(color: AppColors.primary, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: Text(
                'CLEAR FILTER',
                style: AppTypography.labelCaps.copyWith(color: AppColors.primary),
              ),
            )
          else
            FilledButton(
              onPressed: onReset,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: Text(
                'ADJUST MOOD & LOCATION',
                style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary),
              ),
            ),
        ],
      ),
    );
  }
}
