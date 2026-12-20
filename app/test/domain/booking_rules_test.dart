import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/domain/models/booking_status.dart';
import 'package:soccer/domain/services/booking_rules.dart';

void main() {
  group('BookingRules.overlaps', () {
    test('detects identical ranges', () {
      expect(
        BookingRules.overlaps(
          startA: '19:00',
          endA: '20:00',
          startB: '19:00',
          endB: '20:00',
        ),
        isTrue,
      );
    });

    test('detects a partially overlapping range', () {
      expect(
        BookingRules.overlaps(
          startA: '19:00',
          endA: '20:00',
          startB: '19:30',
          endB: '20:30',
        ),
        isTrue,
      );
    });

    test('allows back-to-back ranges', () {
      expect(
        BookingRules.overlaps(
          startA: '19:00',
          endA: '20:00',
          startB: '20:00',
          endB: '21:00',
        ),
        isFalse,
      );
    });

    test('allows separate ranges', () {
      expect(
        BookingRules.overlaps(
          startA: '08:00',
          endA: '09:00',
          startB: '19:00',
          endB: '20:00',
        ),
        isFalse,
      );
    });
  });

  group('BookingStatus.blocksSlot', () {
    test('only booked and completed occupy a slot', () {
      expect(BookingStatus.booked.blocksSlot, isTrue);
      expect(BookingStatus.completed.blocksSlot, isTrue);
      expect(BookingStatus.cancelled.blocksSlot, isFalse);
    });

    test('only completed counts as income', () {
      expect(BookingStatus.completed.countsAsIncome, isTrue);
      expect(BookingStatus.booked.countsAsIncome, isFalse);
      expect(BookingStatus.cancelled.countsAsIncome, isFalse);
    });
  });
}
