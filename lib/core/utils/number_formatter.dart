/// Compact formatting for follower / star counts.
///
/// GitHub itself renders `1.2k` rather than `1200`, and the compact form keeps
/// stat chips from reflowing on narrow phones.
abstract final class NumberFormatter {
  const NumberFormatter._();

  /// Formats [value] as a short, human-scannable string.
  ///
  /// ```text
  ///      0 → 0
  ///    999 → 999
  ///   1200 → 1.2k
  ///  12500 → 12.5k
  /// 150000 → 150k
  /// 2400000 → 2.4M
  /// ```
  static String compact(int value) {
    if (value < 0) return '0';
    if (value < 1000) return '$value';
    if (value < 1000000) return '${_trim(value / 1000)}k';
    if (value < 1000000000) return '${_trim(value / 1000000)}M';
    return '${_trim(value / 1000000000)}B';
  }

  /// Full form with thousands separators, e.g. `12,500`. Used for semantic
  /// labels so screen readers announce the exact value.
  static String full(int value) {
    final String digits = value.abs().toString();
    final StringBuffer buffer = StringBuffer(value < 0 ? '-' : '');
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// One decimal place, but only when it adds information: `1.2k`, not `2.0k`.
  static String _trim(double value) {
    // Values of 100 and above are wide enough already; drop the decimal.
    if (value >= 100) return value.round().toString();
    final double rounded = (value * 10).roundToDouble() / 10;
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toStringAsFixed(1);
  }
}
