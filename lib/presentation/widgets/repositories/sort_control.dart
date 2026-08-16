import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/entities/github_repository.dart';

/// Segmented control for the repository ordering.
///
/// A segmented control (rather than a popup menu) keeps both options and the
/// active one visible at a glance, which matters when the sort changes what
/// the whole list means. Each segment carries an icon *and* a label, so the
/// selection is never signalled by colour alone.
class SortControl extends StatelessWidget {
  const SortControl({
    required this.value,
    required this.onChanged,
    this.isEnabled = true,
    super.key,
  });

  final RepositorySort value;
  final ValueChanged<RepositorySort> onChanged;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // Measure whether "Recently updated" fits its segment instead of
        // guessing a breakpoint; falls back to "Updated" only when it doesn't.
        final bool useShortLabel = !_labelFits(
          context,
          theme,
          AppStrings.sortByUpdated,
          constraints.maxWidth / 2,
        );

        return _build(context, theme, useShortLabel);
      },
    );
  }

  /// Whether [label] renders on one line inside a segment [segmentWidth] wide.
  static bool _labelFits(
    BuildContext context,
    ThemeData theme,
    String label,
    double segmentWidth,
  ) {
    // An unbounded parent (a Row without Expanded) would make the check
    // meaningless; assume the label fits and let the caller's layout decide.
    if (!segmentWidth.isFinite) return true;

    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: theme.textTheme.labelMedium),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();

    final double textWidth = painter.width;
    painter.dispose();

    // Icon, the gap SegmentedButton puts after it, our horizontal padding on
    // both sides, and a little slack so the label never sits flush.
    const double chrome = 18 + AppSpacing.sm + (AppSpacing.sm * 2) + AppSpacing.xs;
    return textWidth + chrome <= segmentWidth;
  }

  Widget _build(BuildContext context, ThemeData theme, bool useShortLabel) {
    return Semantics(
      // The visible prefix was dropped so both segments get the full width;
      // screen readers still hear what the control does.
      label: AppStrings.sortBy,
      container: true,
      child: SegmentedButton<RepositorySort>(
        // Fills the row and splits it evenly, so the two options are the same
        // size instead of each sizing to its own label.
        expandedInsets: EdgeInsets.zero,
        segments: <ButtonSegment<RepositorySort>>[
          const ButtonSegment<RepositorySort>(
            value: RepositorySort.stars,
            label: Text(AppStrings.sortByStars, maxLines: 1),
            icon: Icon(Icons.star_rounded, size: 18),
          ),
          ButtonSegment<RepositorySort>(
            value: RepositorySort.recentlyUpdated,
            label: Text(
              useShortLabel
                  ? AppStrings.sortByUpdatedShort
                  : AppStrings.sortByUpdated,
              maxLines: 1,
            ),
            icon: const Icon(Icons.schedule_rounded, size: 18),
          ),
        ],
        selected: <RepositorySort>{value},
        showSelectedIcon: false,
        onSelectionChanged: isEnabled
            ? (Set<RepositorySort> selection) => onChanged(selection.first)
            : null,
        style: SegmentedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          textStyle: theme.textTheme.labelMedium,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}
