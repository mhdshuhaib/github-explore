import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../core/widgets/fade_slide_in.dart';

/// One figure from a profile — followers, following or repository count.
///
/// The compact value is shown, while the semantic label announces the exact
/// number so screen-reader users are not told "one point two k".
class ProfileStat extends StatelessWidget {
  const ProfileStat({
    required this.label,
    required this.value,
    required this.icon,
    super.key,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      label: '$label: ${NumberFormatter.full(value)}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: scheme.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: scheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.sm),
            Text(
              NumberFormatter.compact(value),
              style: theme.textTheme.titleMedium,
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// The three stats in a row, animated in one after another.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({required this.stats, super.key});

  final List<ProfileStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < stats.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.md),
          Expanded(
            child: FadeSlideIn(
              delay: Duration(milliseconds: 90 + i * 70),
              offset: 10,
              child: stats[i],
            ),
          ),
        ],
      ],
    );
  }
}
