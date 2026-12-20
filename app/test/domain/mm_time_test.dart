import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/core/utils/mm_time.dart';

void main() {
  group('month arithmetic across year boundaries', () {
    test('December + 1 becomes January of the next year', () {
      expect(MmtTime.shiftMonth('2026-12', 1), '2027-01');
    });

    test('January - 1 becomes December of the previous year', () {
      expect(MmtTime.shiftMonth('2026-01', -1), '2025-12');
    });

    test('shifts by more than a year', () {
      expect(MmtTime.shiftMonth('2026-05', 14), '2027-07');
      expect(MmtTime.shiftMonth('2026-05', -17), '2024-12');
    });

    test('invalid month is returned unchanged', () {
      expect(MmtTime.shiftMonth('2026-13', 1), '2026-13');
      expect(MmtTime.shiftMonth('not-a-month', 1), 'not-a-month');
    });
  });

  group('calendar edge cases', () {
    test('leap day is valid in a leap year', () {
      expect(MmtTime.isValidDate('2028-02-29'), isTrue);
      expect(MmtTime.isValidDate('2024-02-29'), isTrue);
    });

    test('leap day is rejected in a non-leap year', () {
      expect(MmtTime.isValidDate('2027-02-29'), isFalse);
      expect(MmtTime.isValidDate('2026-02-29'), isFalse);
    });

    test('month/date parsing handles the last day of each month', () {
      expect(MmtTime.isValidDate('2026-12-31'), isTrue);
      expect(MmtTime.isValidDate('2026-11-31'), isFalse);
    });

    test('addMinutes refuses to cross midnight', () {
      expect(MmtTime.addMinutes('23:00', 60), isNull);
      expect(MmtTime.addMinutes('22:00', 60), '23:00');
      expect(MmtTime.addMinutes('06:00', -60), '05:00');
      expect(MmtTime.addMinutes('00:30', -60), isNull);
    });

    test('hourly slots cover 06:00 through 22:00', () {
      final slots = MmtTime.hourlySlots();
      expect(slots, hasLength(17));
      expect(slots.first, '06:00');
      expect(slots.last, '22:00');
      expect(slots, contains('12:00'));
    });

    test('dateString pads single digit months and days', () {
      expect(MmtTime.dateString(DateTime.utc(2026, 1, 5)), '2026-01-05');
      expect(MmtTime.monthString(DateTime.utc(2026, 9, 1)), '2026-09');
    });
  });
}
