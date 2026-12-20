/// Myanmar Standard Time (UTC+06:30) helpers.
///
/// Booking dates and times are stored as strings (`YYYY-MM-DD`, `HH:mm`) so
/// that a timezone change never shifts a match to another day.
class MmtTime {
  const MmtTime._();

  static const Duration offset = Duration(hours: 6, minutes: 30);

  /// Wall-clock "now" in Myanmar, represented as a UTC [DateTime] whose
  /// fields (year, month, day, hour, minute) are Myanmar local values.
  static DateTime now() => DateTime.now().toUtc().add(offset);

  static String today() => dateString(now());

  static String dateString(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static String timeString(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// `YYYY-MM` for month-scoped queries.
  static String monthString(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    return '$year-$month';
  }

  static String currentMonth() => monthString(now());

  static String monthOf(String isoDate) =>
      isoDate.length >= 7 ? isoDate.substring(0, 7) : '';

  /// Parses `YYYY-MM` into the first day of that month.
  static DateTime? parseMonth(String month) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(month);
    if (match == null) return null;

    final year = int.parse(match.group(1)!);
    final monthNumber = int.parse(match.group(2)!);
    if (monthNumber < 1 || monthNumber > 12) return null;

    final value = DateTime.utc(year, monthNumber, 1);
    if (value.year != year || value.month != monthNumber) return null;
    return value;
  }

  static bool isValidMonth(String month) => parseMonth(month) != null;

  /// Returns `YYYY-MM` shifted by [months], or the input when invalid.
  static String shiftMonth(String month, int months) {
    final parsed = parseMonth(month);
    if (parsed == null) return month;

    final total = parsed.year * 12 + (parsed.month - 1) + months;
    final year = total ~/ 12;
    final monthNumber = total % 12 + 1;
    return '${year.toString().padLeft(4, '0')}-'
        '${monthNumber.toString().padLeft(2, '0')}';
  }

  /// First date string of a month (`YYYY-MM-01`).
  static String firstDateOfMonth(String month) => '$month-01';

  /// Parses a Myanmar wall-clock date + time into a UTC [DateTime] carrying
  /// the same field values. Returns `null` for invalid dates/times
  /// (including impossible dates such as `2026-02-31`).
  static DateTime? parseDateTime(String date, String time) {
    final dateMatch = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(date);
    final timeMatch = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time);
    if (dateMatch == null || timeMatch == null) return null;

    final year = int.parse(dateMatch.group(1)!);
    final month = int.parse(dateMatch.group(2)!);
    final day = int.parse(dateMatch.group(3)!);
    final hour = int.parse(timeMatch.group(1)!);
    final minute = int.parse(timeMatch.group(2)!);

    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;
    if (hour > 23 || minute > 59) return null;

    final value = DateTime.utc(year, month, day, hour, minute);
    if (value.year != year ||
        value.month != month ||
        value.day != day ||
        value.hour != hour ||
        value.minute != minute) {
      return null;
    }
    return value;
  }

  static bool isValidDate(String date) => parseDateTime(date, '00:00') != null;

  static bool isValidTime(String time) =>
      parseDateTime('2000-01-01', time) != null;

  /// Adds [minutes] to an `HH:mm` string, returning `null` when the result
  /// falls outside the same day.
  static String? addMinutes(String time, int minutes) {
    final parsed = _minutesOfDay(time);
    if (parsed == null) return null;
    final total = parsed + minutes;
    if (total < 0 || total >= 24 * 60) return null;
    final hour = (total ~/ 60).toString().padLeft(2, '0');
    final minute = (total % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Difference in minutes (`end - start`), or `null` when either time is
  /// invalid.
  static int? minutesBetween(String start, String end) {
    final startMinutes = _minutesOfDay(start);
    final endMinutes = _minutesOfDay(end);
    if (startMinutes == null || endMinutes == null) return null;
    return endMinutes - startMinutes;
  }

  /// Default one-hour slots, 06:00 through 22:00 (ending 23:00).
  static List<String> hourlySlots({int firstHour = 6, int lastStartHour = 22}) {
    return [
      for (var hour = firstHour; hour <= lastStartHour; hour++)
        '${hour.toString().padLeft(2, '0')}:00',
    ];
  }

  static int? _minutesOfDay(String time) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time);
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return hour * 60 + minute;
  }
}
