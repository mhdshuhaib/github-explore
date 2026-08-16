/// Spacing, radius and breakpoint scale.
///
/// A single scale keeps rhythm consistent across screens and removes the
/// temptation to sprinkle magic numbers through widget code.
abstract final class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class AppBreakpoints {
  const AppBreakpoints._();

  /// Below this width we treat the device as a compact phone.
  static const double compact = 400;

  /// At or above this width we lay out for tablets / large foldables.
  static const double expanded = 720;

  /// Content never stretches wider than this, so text stays readable on
  /// tablets and desktop-sized windows.
  static const double maxContentWidth = 720;

  /// Minimum tap target, matching the Material accessibility guideline.
  static const double minTapTarget = 48;
}

abstract final class AppDurations {
  const AppDurations._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 480);

  /// Delay between consecutive items in a staggered list animation.
  static const Duration stagger = Duration(milliseconds: 55);

  /// Cap on the stagger so long lists do not take seconds to appear.
  static const int maxStaggeredItems = 12;
}
