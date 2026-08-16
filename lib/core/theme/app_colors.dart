import 'package:flutter/material.dart';

/// Semantic palette for both themes.
///
/// The neutrals borrow GitHub's familiar surface ramp so the app feels native
/// to the domain, while the violet accent gives Octoscope its own identity
/// instead of cloning GitHub's blue.
abstract final class AppColors {
  const AppColors._();

  // Brand
  static const Color brand = Color(0xFF6B4EFF);
  static const Color brandDark = Color(0xFF9B87FF);
  static const Color brandSoft = Color(0xFFEEEAFF);
  static const Color brandSoftDark = Color(0xFF241D4A);

  // Light neutrals
  static const Color lightBackground = Color(0xFFFBFCFD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF3F5F8);
  static const Color lightBorder = Color(0xFFD8DEE6);
  static const Color lightTextPrimary = Color(0xFF15181D);
  static const Color lightTextSecondary = Color(0xFF59636E);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkSurfaceMuted = Color(0xFF1C232C);
  static const Color darkBorder = Color(0xFF2E3742);
  static const Color darkTextPrimary = Color(0xFFE6EDF3);
  static const Color darkTextSecondary = Color(0xFF9BA6B2);

  // Status
  static const Color success = Color(0xFF1A7F37);
  static const Color successDark = Color(0xFF3FB950);
  static const Color warning = Color(0xFF9A6700);
  static const Color warningDark = Color(0xFFD29922);
  static const Color danger = Color(0xFFCF222E);
  static const Color dangerDark = Color(0xFFF85149);

  /// Splash backdrop — the near-black page the icon artwork floats on, used
  /// regardless of theme so the launch moment matches the app icon.
  static const Color splashBackground = Color(0xFF131720);

  /// Star icon colour — amber in both themes, tuned for contrast.
  static const Color star = Color(0xFFBF8700);
  static const Color starDark = Color(0xFFE3B341);

  /// Colours GitHub uses for the most common languages. Falls back to a
  /// deterministic hash colour so every language still gets a stable dot.
  static const Map<String, Color> languageColors = <String, Color>{
    'Dart': Color(0xFF00B4AB),
    'JavaScript': Color(0xFFF1E05A),
    'TypeScript': Color(0xFF3178C6),
    'Python': Color(0xFF3572A5),
    'Java': Color(0xFFB07219),
    'Kotlin': Color(0xFFA97BFF),
    'Swift': Color(0xFFF05138),
    'Go': Color(0xFF00ADD8),
    'Rust': Color(0xFFDEA584),
    'C': Color(0xFF555555),
    'C++': Color(0xFFF34B7D),
    'C#': Color(0xFF178600),
    'Ruby': Color(0xFF701516),
    'PHP': Color(0xFF4F5D95),
    'Shell': Color(0xFF89E051),
    'HTML': Color(0xFFE34C26),
    'CSS': Color(0xFF563D7C),
    'Vue': Color(0xFF41B883),
    'Objective-C': Color(0xFF438EFF),
    'Scala': Color(0xFFC22D40),
    'Elixir': Color(0xFF6E4A7E),
    'Haskell': Color(0xFF5E5086),
    'Lua': Color(0xFF000080),
    'Jupyter Notebook': Color(0xFFDA5B0B),
  };

  /// A stable, legible colour for [language], including ones not in the table
  /// above. Clamps lightness so entries like C's near-black `#555555` stay
  /// visible on a dark surface.
  static Color forLanguage(
    String? language, {
    Brightness brightness = Brightness.light,
  }) {
    if (language == null || language.isEmpty) {
      return _legible(const Color(0xFF8B949E), brightness);
    }

    final Color? known = languageColors[language];
    if (known != null) return _legible(known, brightness);

    // Deterministic hue from the name keeps the dot consistent across
    // rebuilds and sessions without hardcoding every language on GitHub.
    final int hash = language.codeUnits.fold(
      0,
      (int acc, int unit) => (acc * 31 + unit) & 0x7FFFFFFF,
    );
    return _legible(
      HSLColor.fromAHSL(1, (hash % 360).toDouble(), 0.55, 0.55).toColor(),
      brightness,
    );
  }

  static Color _legible(Color color, Brightness brightness) {
    final HSLColor hsl = HSLColor.fromColor(color);
    final double lightness = brightness == Brightness.dark
        ? hsl.lightness.clamp(0.45, 0.85)
        : hsl.lightness.clamp(0.20, 0.65);
    return hsl.withLightness(lightness).toColor();
  }
}
