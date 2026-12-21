import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:soccer/core/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('formatClockTime', () {
    test('formats morning hours with AM', () {
      expect(formatClockTime('06:00'), '6:00 AM');
      expect(formatClockTime('11:59'), '11:59 AM');
    });

    test('formats midnight and noon as 12', () {
      expect(formatClockTime('00:00'), '12:00 AM');
      expect(formatClockTime('00:05'), '12:05 AM');
      expect(formatClockTime('12:00'), '12:00 PM');
      expect(formatClockTime('12:30'), '12:30 PM');
    });

    test('formats afternoon and evening hours with PM', () {
      expect(formatClockTime('13:00'), '1:00 PM');
      expect(formatClockTime('19:00'), '7:00 PM');
      expect(formatClockTime('23:00'), '11:00 PM');
    });

    test('leaves invalid values untouched', () {
      expect(formatClockTime('24:00'), '24:00');
      expect(formatClockTime('not-a-time'), 'not-a-time');
    });
  });

  test('formatTimeRange uses 12-hour labels', () {
    expect(formatTimeRange('06:00', '07:00'), '6:00 AM – 7:00 AM');
    expect(formatTimeRange('19:00', '20:00'), '7:00 PM – 8:00 PM');
    expect(formatTimeRange('23:00', '23:00'), '11:00 PM – 11:00 PM');
  });

  test('formatSyncTimestamp shows Myanmar time with AM/PM', () {
    final timestamp = DateTime.utc(2026, 12, 20, 16, 30);
    expect(formatSyncTimestamp(timestamp, locale: 'en'), '20 Dec, 11:00 PM');
  });
}
