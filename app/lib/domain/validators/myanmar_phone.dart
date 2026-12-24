final RegExp _myanmarPhonePattern = RegExp(r'^(?:\+?959|09)\d{9}$');
final RegExp _phoneSeparators = RegExp(r'[\s\-()]');

/// Removes visual separators from a phone number without changing the value.
String compactMyanmarPhone(String value) =>
    value.trim().replaceAll(_phoneSeparators, '');

/// Accepts Myanmar mobile numbers in local or international form:
/// `09xxxxxxxxx`, `959xxxxxxxxx`, `+959xxxxxxxxx` (with optional separators).
bool isValidMyanmarPhone(String value) =>
    _myanmarPhonePattern.hasMatch(compactMyanmarPhone(value));
