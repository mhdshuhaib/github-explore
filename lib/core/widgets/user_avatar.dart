import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import 'shimmer_box.dart';

/// A circular, cached avatar with graceful fallbacks.
///
/// Cached on disk since it's the most-repeated network image in the app.
/// Falls back to the user's initial when the URL is missing or the fetch
/// fails.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.url,
    required this.fallbackLabel,
    this.size = 48,
    this.borderColor,
    super.key,
  });

  final String? url;

  /// Name or handle used for the initial and the semantic label.
  final String fallbackLabel;

  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color border = borderColor ?? scheme.outline;

    return Semantics(
      label: AppStrings.avatarOf(fallbackLabel),
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: border),
          color: scheme.surfaceContainerHighest,
        ),
        clipBehavior: Clip.antiAlias,
        child: (url == null || url!.isEmpty)
            ? _initial(context)
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (_, _) => ShimmerBox.circle(size: size),
                errorWidget: (_, _, _) => _initial(context),
              ),
      ),
    );
  }

  Widget _initial(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String initial = fallbackLabel.isEmpty
        ? '?'
        : fallbackLabel.characters.first.toUpperCase();

    return ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
