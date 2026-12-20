import 'dart:math';

/// 12-character recovery codes, shown once and stored only as a hash.
class RecoveryCode {
  const RecoveryCode._();

  static const int length = 12;

  /// Removed ambiguous characters (0/O, 1/I/L).
  static const String alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String generate({Random? random}) {
    final source = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var index = 0; index < length; index++) {
      buffer.write(alphabet[source.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }

  /// `ABCD-EFGH-JKLM` for display / reading aloud.
  static String format(String code) {
    final normalized = normalize(code);
    final groups = <String>[];
    for (var start = 0; start < normalized.length; start += 4) {
      final end = min(start + 4, normalized.length);
      groups.add(normalized.substring(start, end));
    }
    return groups.join('-');
  }

  /// Uppercase, letters/digits only — used before hashing/verifying.
  static String normalize(String code) {
    return code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
  }

  static bool isWellFormed(String code) {
    final normalized = normalize(code);
    if (normalized.length != length) return false;
    return normalized.split('').every(alphabet.contains);
  }
}
