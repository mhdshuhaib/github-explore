import 'package:intl/intl.dart';

/// Human-friendly relative dates for repository timestamps.
abstract final class DateFormatter {
  const DateFormatter._();

  static final DateFormat _sameYear = DateFormat('MMM d');
  static final DateFormat _otherYear = DateFormat('MMM d, y');

  /// Renders [date] relative to [now] (defaults to the current time).
  /// Falls back to a calendar date after a month — "37 days ago" is harder
  /// to place than "Jul 10".
  ///
  /// ```text
  ///   30 seconds → just now
  ///    5 minutes → 5 minutes ago
  ///      3 hours → 3 hours ago
  ///       2 days → 2 days ago
  ///      3 weeks → 3 weeks ago
  ///     2 months → Jun 14
  ///      2 years → Aug 10, 2024
  /// ```
  static String relative(DateTime? date, {DateTime? now}) {
    if (date == null) return 'Unknown';

    final DateTime reference = now ?? DateTime.now();
    final DateTime local = date.toLocal();
    final Duration diff = reference.difference(local);

    // Clock skew or a future timestamp — treat as current rather than
    // rendering a negative duration.
    if (diff.isNegative) return 'just now';

    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return _plural(diff.inMinutes, 'minute');
    if (diff.inHours < 24) return _plural(diff.inHours, 'hour');
    if (diff.inDays < 7) return _plural(diff.inDays, 'day');
    if (diff.inDays < 30) return _plural(diff.inDays ~/ 7, 'week');

    return local.year == reference.year
        ? _sameYear.format(local)
        : _otherYear.format(local);
  }

  static String _plural(int value, String unit) =>
      '$value ${value == 1 ? unit : '${unit}s'} ago';

  /// Absolute date, used for tooltips and semantic labels.
  static String absolute(DateTime? date) =>
      date == null ? 'Unknown' : _otherYear.format(date.toLocal());
}
