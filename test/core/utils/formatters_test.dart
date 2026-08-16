import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/utils/date_formatter.dart';
import 'package:github_explorer/core/utils/number_formatter.dart';

void main() {
  group('NumberFormatter.compact', () {
    test('leaves values under a thousand alone', () {
      expect(NumberFormatter.compact(0), '0');
      expect(NumberFormatter.compact(7), '7');
      expect(NumberFormatter.compact(999), '999');
    });

    test('abbreviates thousands', () {
      expect(NumberFormatter.compact(1000), '1k');
      expect(NumberFormatter.compact(1200), '1.2k');
      expect(NumberFormatter.compact(12500), '12.5k');
      expect(NumberFormatter.compact(150000), '150k');
    });

    test('abbreviates millions and billions', () {
      expect(NumberFormatter.compact(2400000), '2.4M');
      expect(NumberFormatter.compact(1000000000), '1B');
    });

    test('drops a trailing .0 rather than printing "2.0k"', () {
      expect(NumberFormatter.compact(2000), '2k');
    });

    test('clamps negatives, which the API should never send', () {
      expect(NumberFormatter.compact(-5), '0');
    });
  });

  group('NumberFormatter.full', () {
    test('groups thousands', () {
      expect(NumberFormatter.full(0), '0');
      expect(NumberFormatter.full(999), '999');
      expect(NumberFormatter.full(1200), '1,200');
      expect(NumberFormatter.full(15420), '15,420');
      expect(NumberFormatter.full(1234567), '1,234,567');
    });
  });

  group('DateFormatter.relative', () {
    final DateTime now = DateTime.utc(2026, 8, 16, 12);

    test('describes recent timestamps as elapsed time', () {
      expect(
        DateFormatter.relative(now.subtract(const Duration(seconds: 20)), now: now),
        'just now',
      );
      expect(
        DateFormatter.relative(now.subtract(const Duration(minutes: 5)), now: now),
        '5 minutes ago',
      );
      expect(
        DateFormatter.relative(now.subtract(const Duration(hours: 3)), now: now),
        '3 hours ago',
      );
      expect(
        DateFormatter.relative(now.subtract(const Duration(days: 2)), now: now),
        '2 days ago',
      );
      expect(
        DateFormatter.relative(now.subtract(const Duration(days: 21)), now: now),
        '3 weeks ago',
      );
    });

    test('uses the singular form for a count of one', () {
      expect(
        DateFormatter.relative(now.subtract(const Duration(days: 1)), now: now),
        '1 day ago',
      );
    });

    test('switches to a calendar date beyond a month', () {
      expect(
        DateFormatter.relative(DateTime.utc(2026, 6, 14, 12), now: now),
        'Jun 14',
      );
    });

    test('includes the year for older dates', () {
      expect(
        DateFormatter.relative(DateTime.utc(2024, 8, 10, 12), now: now),
        'Aug 10, 2024',
      );
    });

    test('handles a null timestamp', () {
      expect(DateFormatter.relative(null), 'Unknown');
    });

    test('treats a future timestamp as current rather than negative', () {
      expect(
        DateFormatter.relative(now.add(const Duration(hours: 2)), now: now),
        'just now',
      );
    });
  });
}
