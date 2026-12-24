import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/domain/validators/myanmar_phone.dart';

void main() {
  group('Myanmar phone validation', () {
    test('accepts local and international mobile formats with separators', () {
      for (final phone in [
        '09123456789',
        '09 123 456 789',
        '09-987-654-321',
        '(09) 123 456 789',
        '+959987654321',
        '+95 9 987 654 321',
        '959987654321',
        '959 987 654 321',
      ]) {
        expect(isValidMyanmarPhone(phone), isTrue, reason: phone);
      }
    });

    test('rejects short, non-mobile and malformed phone numbers', () {
      for (final phone in [
        '',
        '123456',
        '091234',
        '08123456789',
        '0998765432a',
        '099876543210',
        '+95998765432',
        '+951234567890',
        '++959987654321',
        '09 1234 567890',
      ]) {
        expect(isValidMyanmarPhone(phone), isFalse, reason: phone);
      }
    });
  });
}
