/// Defensive readers for decoded JSON maps.
///
/// The GitHub API returns nulls for a lot of optional fields (`name`, `bio`,
/// `description`, `language`), and third-party mirrors occasionally send a
/// number where a string is expected. These helpers make `fromJson` total:
/// they never throw and never require a `!`.
extension JsonReader on Map<String, dynamic> {
  String? readStringOrNull(String key) {
    final Object? value = this[key];
    if (value == null) return null;
    if (value is String) {
      final String trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return value.toString();
  }

  String readString(String key, {String fallback = ''}) =>
      readStringOrNull(key) ?? fallback;

  int readInt(String key, {int fallback = 0}) {
    final Object? value = this[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  bool readBool(String key, {bool fallback = false}) {
    final Object? value = this[key];
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return fallback;
  }

  /// Parses an ISO-8601 timestamp, returning `null` for missing or malformed
  /// values rather than throwing a [FormatException] mid-list.
  DateTime? readDateOrNull(String key) {
    final String? raw = readStringOrNull(key);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }
}
