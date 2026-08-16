import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fade_slide_in.dart';

/// The landing hero: mark, title and one line of supporting copy.
///
/// Collapses to a horizontal row once a profile is on screen, so the result
/// gets the vertical space instead of the branding.
class SearchHeader extends StatelessWidget {
  const SearchHeader({this.isCollapsed = false, super.key});

  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AnimatedSize(
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: isCollapsed ? _compact(theme) : _hero(theme),
    );
  }

  Widget _hero(ThemeData theme) {
    return Column(
      key: const ValueKey<String>('hero'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const FadeSlideIn(child: _BrandMark(size: 56)),
        const SizedBox(height: AppSpacing.xl),
        FadeSlideIn(
          delay: const Duration(milliseconds: 60),
          child: Text(AppStrings.appTagline, style: theme.textTheme.displaySmall),
        ),
        const SizedBox(height: AppSpacing.sm),
        FadeSlideIn(
          delay: const Duration(milliseconds: 110),
          child: Text(
            AppStrings.appSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _compact(ThemeData theme) {
    return Row(
      key: const ValueKey<String>('compact'),
      children: const <Widget>[_BrandMark(size: 36)],
    );
  }
}

/// The app mark — same artwork as the launcher icon.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  /// The asset already carries its own rounded silhouette on transparency;
  /// this is only used to shape the shadow beneath it.
  static const double _radiusRatio = 0.225;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.appName,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * _radiusRatio),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: size * 0.28,
              offset: Offset(0, size * 0.10),
            ),
          ],
        ),
        child: Image.asset(
          AppAssets.brandMark,
          width: size,
          height: size,
          // The source is 512 px square; letting it scale down cleanly matters
          // most at the collapsed 36 px size.
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}
