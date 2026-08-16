import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/responsive_shell.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../domain/entities/github_user.dart';
import 'profile_stat.dart';

/// The search result: a tappable card summarising a GitHub profile.
///
/// Tapping anywhere on the card opens the repositories screen — the card is
/// one large target rather than a small "view" link, which is easier to hit
/// and clearer about what is interactive.
class ProfileCard extends StatelessWidget {
  const ProfileCard({required this.user, required this.onTap, super.key});

  final GitHubUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isCompact = context.isCompact;
    final double avatarSize = isCompact ? 64 : 76;

    return FadeSlideIn(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // The avatar is the shared element with the repositories
                    // screen's app bar, so the transition feels continuous.
                    Hero(
                      tag: 'avatar-${user.login}',
                      child: UserAvatar(
                        url: user.avatarUrl,
                        fallbackLabel: user.displayName,
                        size: avatarSize,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: _Identity(user: user)),
                  ],
                ),

                if (user.bio != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    user.bio!,
                    style: theme.textTheme.bodyMedium,
                    // Long bios are common; four lines is enough to convey
                    // who someone is without pushing the stats off screen.
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                if (user.location != null || user.company != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  _MetaRow(user: user),
                ],

                const SizedBox(height: AppSpacing.lg),
                ProfileStatsRow(
                  stats: <ProfileStat>[
                    ProfileStat(
                      label: AppStrings.followers,
                      value: user.followers,
                      icon: Icons.people_outline_rounded,
                    ),
                    ProfileStat(
                      label: AppStrings.following,
                      value: user.following,
                      icon: Icons.person_add_alt_outlined,
                    ),
                    ProfileStat(
                      label: AppStrings.repositories,
                      value: user.publicRepos,
                      icon: Icons.folder_copy_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),
                // A visible call to action, so the card does not rely on the
                // user guessing that it is tappable.
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      AppStrings.viewRepositories,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.user});

  final GitHubUser user;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          user.displayName,
          style: theme.textTheme.headlineSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (user.hasDistinctName) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            '@${user.login}',
            style: theme.textTheme.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (user.bio == null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.noBio,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

/// Company and location, wrapped so they never overflow on narrow screens.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.user});

  final GitHubUser user;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = theme.colorScheme.onSurfaceVariant;

    Widget item(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: color),
        const SizedBox(width: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(
            text,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: <Widget>[
        if (user.company != null)
          item(Icons.apartment_rounded, user.company!),
        if (user.location != null)
          item(Icons.place_outlined, user.location!),
      ],
    );
  }
}
