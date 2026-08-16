import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../domain/entities/github_repository.dart';

/// One repository in the list: name, description, and a metadata row of
/// language, stars and last-updated.
class RepositoryCard extends StatelessWidget {
  const RepositoryCard({required this.repository, super.key});

  final GitHubRepository repository;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final String description =
        repository.description ?? AppStrings.noDescription;
    final bool hasDescription = repository.description != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  repository.isFork
                      ? Icons.call_split_rounded
                      : Icons.book_outlined,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    repository.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (repository.isArchived) ...<Widget>[
                  const SizedBox(width: AppSpacing.sm),
                  const _Badge(label: 'Archived'),
                ],
              ],
            ),

            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                // A missing description is set apart typographically as well
                // as by wording, so it does not read as real content.
                fontStyle: hasDescription ? FontStyle.normal : FontStyle.italic,
                color: hasDescription
                    ? scheme.onSurfaceVariant
                    : scheme.onSurfaceVariant.withValues(alpha: 0.75),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: AppSpacing.md),
            // Wrap, not Row: on a narrow phone the metadata flows onto a
            // second line instead of overflowing.
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _LanguageChip(language: repository.language),
                _StarCount(count: repository.stargazersCount),
                _UpdatedAt(date: repository.updatedAt),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.language});

  final String? language;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String label = language ?? AppStrings.unknownLanguage;

    return Semantics(
      label: 'Language: $label',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.forLanguage(
                language,
                brightness: theme.brightness,
              ),
              shape: BoxShape.circle,
              // A ring keeps pale language colours (JavaScript's yellow)
              // visible against a light surface.
              border: Border.all(color: theme.colorScheme.outline, width: 0.5),
            ),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StarCount extends StatelessWidget {
  const _StarCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Semantics(
      label: AppStrings.starCount(count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.star_rounded,
            size: 16,
            color: isDark ? AppColors.starDark : AppColors.star,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            NumberFormatter.compact(count),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _UpdatedAt extends StatelessWidget {
  const _UpdatedAt({required this.date});

  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Tooltip(
      message: DateFormatter.absolute(date),
      child: Text(
        AppStrings.updatedPrefix(DateFormatter.relative(date)),
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Text(label, style: theme.textTheme.labelSmall),
    );
  }
}
