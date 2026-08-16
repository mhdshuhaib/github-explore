import '../../core/constants/app_strings.dart';

/// Validates a GitHub handle before spending a network request on it.
///
/// Mirrors GitHub's own rules: alphanumerics and single hyphens, no leading
/// or trailing hyphen, 1-39 characters.
class ValidateUsername {
  const ValidateUsername();

  static final RegExp _pattern = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}$',
  );

  /// Returns an error message, or `null` when [input] is acceptable.
  String? call(String? input) {
    final String value = (input ?? '').trim();
    if (value.isEmpty) return AppStrings.searchEmptyError;
    if (!_pattern.hasMatch(value)) return AppStrings.searchInvalidError;
    return null;
  }

  bool isValid(String? input) => call(input) == null;
}
