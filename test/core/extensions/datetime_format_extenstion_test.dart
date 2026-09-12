import 'package:flutter_test/flutter_test.dart';
import 'package:news/core/extensions/datetime_format_extenstion.dart';

void main() {
  group('DateTimeFormatExtension calculateTimeAgo tests', () {
    test('calculates 24 hours ago', () {
      final dateTime = DateTime.now().subtract(const Duration(hours: 24));
      final result = dateTime.calculateTimeAgo;
      expect(result, '1 days ago');
    });

    test('calculates 1 hour ago', () {
      final dateTime = DateTime.now().subtract(const Duration(hours: 1));
      final result = dateTime.calculateTimeAgo;
      expect(result, '1 hours ago');
    });

    test('calculates 1 minute ago', () {
      final dateTime = DateTime.now().subtract(const Duration(minutes: 1));
      final result = dateTime.calculateTimeAgo;
      expect(result, '1 minutes ago');
    });

    test('calculates just now', () {
      final dateTime = DateTime.now();
      final result = dateTime.calculateTimeAgo;
      expect(result, 'Just now');
    });

    test('calculates Future date', () {
      final dateTime = DateTime.now().add(const Duration(days: 2));
      final result = dateTime.calculateTimeAgo;
      expect(result, 'In Future date');
    });
  });
}
