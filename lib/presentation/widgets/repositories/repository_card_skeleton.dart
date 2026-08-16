import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/shimmer_box.dart';

/// Loading placeholder matching [RepositoryCard]'s proportions.
class RepositoryCardSkeleton extends StatelessWidget {
  const RepositoryCardSkeleton({this.titleWidth = 160, super.key});

  /// Varied per item by [RepositoryListSkeleton] so the placeholder list looks
  /// like content rather than a stack of identical bars.
  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ShimmerBox(width: titleWidth, height: 18),
            const SizedBox(height: AppSpacing.md),
            const ShimmerBox(height: 13),
            const SizedBox(height: AppSpacing.sm),
            const ShimmerBox(width: 200, height: 13),
            const SizedBox(height: AppSpacing.lg),
            const Row(
              children: <Widget>[
                ShimmerBox(width: 80, height: 12),
                SizedBox(width: AppSpacing.lg),
                ShimmerBox(width: 44, height: 12),
                SizedBox(width: AppSpacing.lg),
                ShimmerBox(width: 96, height: 12),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A short list of skeleton cards used while repositories load.
class RepositoryListSkeleton extends StatelessWidget {
  const RepositoryListSkeleton({this.itemCount = 5, super.key});

  final int itemCount;

  /// Widths cycled through the placeholder titles.
  static const List<double> _titleWidths = <double>[170, 120, 210, 145, 185];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.loading,
      liveRegion: true,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (BuildContext context, int index) =>
            RepositoryCardSkeleton(
              titleWidth: _titleWidths[index % _titleWidths.length],
            ),
      ),
    );
  }
}
