/// Bundled asset paths.
///
/// Referencing assets through constants means a renamed or moved file breaks
/// at one place rather than failing at runtime wherever it was hardcoded.
abstract final class AppAssets {
  const AppAssets._();

  /// The app logo, sharing its artwork with the platform launcher icons.
  static const String brandMark = 'assets/icon/brand_mark.png';
}
