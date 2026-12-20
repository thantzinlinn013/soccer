import 'package:bcrypt/bcrypt.dart';

import '../../domain/validators/validation_error.dart';

/// bcrypt wrapper so auth code never handles plain-text PIN storage.
class PinHasher {
  const PinHasher({this.logRounds = 10});

  final int logRounds;

  String newSalt() => BCrypt.gensalt(logRounds: logRounds);

  String hash(String value, String salt) => BCrypt.hashpw(value, salt);

  bool verify(String value, String hash) => BCrypt.checkpw(value, hash);
}

class PinValidator {
  const PinValidator._();

  static const int length = 6;

  /// Returns an error code (`pinFormat`) or `null` when valid.
  static String? validate(String pin) {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) return ValidationError.pinFormat;
    return null;
  }
}
