import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../app/theme.dart';

/// Loading skeleton for results list/grid.
class ResultsShimmer extends StatelessWidget {
  const ResultsShimmer({super.key, this.columns = 2});

  final int columns;

  @override
  Widget build(BuildContext context) {
    if (columns > 1) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          childAspectRatio: 0.72,
        ),
        itemCount: columns * 2,
        itemBuilder: (_, __) => const _ShimmerCard(),
      );
    }

    return Column(
      children: List.generate(3, (_) => const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: _ShimmerListRow(),
          )),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceContainer,
      highlightColor: AppColors.surfaceContainerLowest,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.cardRadius),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, width: 120, color: AppColors.surfaceContainerHigh),
                  const SizedBox(height: 8),
                  Container(height: 10, width: double.infinity, color: AppColors.surfaceContainerHigh),
                  const SizedBox(height: 6),
                  Container(height: 10, width: 180, color: AppColors.surfaceContainerHigh),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerListRow extends StatelessWidget {
  const _ShimmerListRow();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceContainer,
      highlightColor: AppColors.surfaceContainerLowest,
      child: Row(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 14, width: 140, color: AppColors.surfaceContainerHigh),
                const SizedBox(height: 8),
                Container(height: 10, width: double.infinity, color: AppColors.surfaceContainerHigh),
                const SizedBox(height: 8),
                Container(height: 10, width: 80, color: AppColors.surfaceContainerHigh),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
