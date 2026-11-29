import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/time_formatter.dart';

void main() {
  group('TimeFormatter', () {
    test('formatMs formats 0 milliseconds as 0:00', () {
      expect(TimeFormatter.formatMs(0), equals('0:00'));
    });

    test('formatMs formats sub-minute duration correctly', () {
      expect(TimeFormatter.formatMs(45000), equals('0:45'));
      expect(TimeFormatter.formatMs(5000), equals('0:05'));
    });

    test('formatMs formats minutes and seconds correctly', () {
      expect(TimeFormatter.formatMs(185000), equals('3:05'));
      expect(TimeFormatter.formatMs(600000), equals('10:00'));
    });

    test('formatMs formats hours, minutes, and seconds correctly', () {
      expect(TimeFormatter.formatMs(3723000), equals('1:02:03'));
    });

    test('formatDuration formats Duration instance correctly', () {
      const duration = Duration(minutes: 4, seconds: 12);
      expect(TimeFormatter.formatDuration(duration), equals('4:12'));
    });
  });
}
