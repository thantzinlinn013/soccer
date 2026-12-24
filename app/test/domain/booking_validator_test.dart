import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/domain/validators/booking_validator.dart';
import 'package:soccer/domain/validators/validation_error.dart';

BookingInput _input({
  String teamName = 'Yangon United',
  String? phone,
  String date = '2026-12-13',
  String startTime = '19:00',
  String endTime = '20:00',
  int price = 30000,
  int? deposit,
}) {
  return BookingInput(
    teamName: teamName,
    phone: phone,
    date: date,
    startTime: startTime,
    endTime: endTime,
    price: price,
    deposit: deposit,
  );
}

void main() {
  group('BookingValidator', () {
    test('accepts a valid one-hour booking', () {
      expect(BookingValidator.validate(_input()), isEmpty);
    });

    test('accepts an optional phone number', () {
      expect(BookingValidator.validate(_input(phone: '09 123 456 789')), isEmpty);
      expect(
        BookingValidator.validate(_input(phone: '+95 9 987 654 321')),
        isEmpty,
      );
    });

    test('rejects an empty team name', () {
      final errors = BookingValidator.validate(_input(teamName: '   '));
      expect(errors['teamName'], ValidationError.required);
    });

    test('rejects a team name longer than 100 characters', () {
      final errors = BookingValidator.validate(_input(teamName: 'a' * 101));
      expect(errors['teamName'], ValidationError.teamTooLong);
    });

    test('rejects a malformed phone number', () {
      final errors = BookingValidator.validate(_input(phone: 'abc'));
      expect(errors['phone'], ValidationError.invalidPhone);

      expect(
        BookingValidator.validate(_input(phone: '123456'))['phone'],
        ValidationError.invalidPhone,
      );
    });

    test('rejects an impossible date', () {
      final errors = BookingValidator.validate(_input(date: '2026-02-31'));
      expect(errors.containsKey('date'), isTrue);
    });

    test('rejects an end time before the start time', () {
      final errors = BookingValidator.validate(
        _input(startTime: '20:00', endTime: '19:00'),
      );
      expect(errors['endTime'], ValidationError.endAfterStart);
    });

    test('rejects a deposit larger than the price', () {
      final errors = BookingValidator.validate(
        _input(price: 30000, deposit: 40000),
      );
      expect(errors['deposit'], ValidationError.depositTooLarge);
    });

    test('rejects a negative price', () {
      final errors = BookingValidator.validate(_input(price: -1));
      expect(errors['price'], ValidationError.nonNegative);
    });
  });
}
