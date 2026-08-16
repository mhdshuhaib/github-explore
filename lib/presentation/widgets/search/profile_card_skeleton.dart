import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/responsive_shell.dart';
import '../../../core/widgets/shimmer_box.dart';

/// Loading placeholder that mirrors [ProfileCard]'s layout, so the result
/// settles into place instead of replacing a spinner with a jump.
class ProfileCardSkeleton extends StatelessWidget {
  const ProfileCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final double avatarSize = context.isCompact ? 64 : 76;

    return Semantics(
      label: AppStrings.loading,
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShimmerBox.circle(size: avatarSize),
                  const SizedBox(width: AppSpacing.lg),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ShimmerBox(width: 170, height: 20),
                        SizedBox(height: AppSpacing.sm),
                        ShimmerBox(width: 100, height: 14),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const ShimmerBox(height: 14),
              const SizedBox(height: AppSpacing.sm),
              const ShimmerBox(width: 220, height: 14),
              const SizedBox(height: AppSpacing.lg),
              const Row(
                children: <Widget>[
                  Expanded(child: ShimmerBox(height: 72)),
                  SizedBox(width: AppSpacing.md),
                  Expanded(child: ShimmerBox(height: 72)),
                  SizedBox(width: AppSpacing.md),
                  Expanded(child: ShimmerBox(height: 72)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
