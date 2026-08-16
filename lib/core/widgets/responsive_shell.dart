import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// Centres content and caps its width.
///
/// Phones get the full width minus a consistent gutter; tablets and large
/// windows get a centred column instead of text lines that run edge to edge
/// and become hard to read.
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
    this.padding,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding:
              padding ??
              EdgeInsets.symmetric(horizontal: context.horizontalGutter),
          child: child,
        ),
      ),
    );
  }
}

/// Screen-size helpers used to make layout decisions readable at the call
/// site — `context.isCompact` rather than a bare `< 400` comparison.
extension ResponsiveContext on BuildContext {
  Size get _size => MediaQuery.sizeOf(this);

  /// Narrow phones, where a couple of extra pixels of padding matter.
  bool get isCompact => _size.width < AppBreakpoints.compact;

  /// Tablets, foldables and desktop-sized windows.
  bool get isExpanded => _size.width >= AppBreakpoints.expanded;

  double get horizontalGutter => isCompact ? AppSpacing.lg : AppSpacing.xl;
}
