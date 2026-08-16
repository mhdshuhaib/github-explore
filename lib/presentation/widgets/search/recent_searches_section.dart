import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../domain/entities/recent_search.dart';

/// The list of previously searched handles.
///
/// Each row re-runs the search on tap and offers an explicit delete, so the
/// history stays under the user's control.
class RecentSearchesSection extends StatelessWidget {
  const RecentSearchesSection({
    required this.searches,
    required this.onSelect,
    required this.onRemove,
    required this.onClearAll,
    super.key,
  });

  final List<RecentSearch> searches;
  final ValueChanged<RecentSearch> onSelect;
  final ValueChanged<RecentSearch> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    if (searches.isEmpty) return const SizedBox.shrink();

    final ThemeData theme = Theme.of(context);

    return FadeSlideIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppStrings.recentSearches,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              TextButton(
                onPressed: onClearAll,
                child: const Text(AppStrings.clearAllRecent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < searches.length; i++) ...<Widget>[
                  if (i > 0) const Divider(height: 1),
                  _RecentSearchTile(
                    // Keyed by login so removing one row animates the right
                    // entry away rather than the last one in the list.
                    key: ValueKey<String>(searches[i].login),
                    search: searches[i],
                    onTap: () => onSelect(searches[i]),
                    onRemove: () => onRemove(searches[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentSearchTile extends StatelessWidget {
  const _RecentSearchTile({
    required this.search,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final RecentSearch search;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.sm,
      ),
      leading: UserAvatar(
        url: search.avatarUrl,
        fallbackLabel: search.displayName,
        size: 40,
      ),
      title: Text(
        search.displayName,
        style: theme.textTheme.titleSmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '@${search.login} · ${DateFormatter.relative(search.searchedAt)}',
        style: theme.textTheme.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        onPressed: onRemove,
        icon: const Icon(Icons.close_rounded, size: 18),
        // The tooltip doubles as the semantic label; a bare close icon is
        // ambiguous when several rows are on screen.
        tooltip: '${AppStrings.removeRecent}: ${search.login}',
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
