import 'package:intl/intl.dart';

import 'mm_time.dart';

final Map<String, DateFormat> _dayFormats = {};
final Map<String, DateFormat> _shortDayFormats = {};
final Map<String, DateFormat> _monthFormats = {};
final Map<String, DateFormat> _shortMonthFormats = {};
final NumberFormat _numberFormat = NumberFormat('#,##0');

DateFormat _dayFormat(String? locale) => _dayFormats.putIfAbsent(
  locale ?? '',
  () => DateFormat('EEE, d MMM yyyy', locale),
);

DateFormat _shortDayFormat(String? locale) => _shortDayFormats.putIfAbsent(
  locale ?? '',
  () => DateFormat('d MMM', locale),
);

DateFormat _monthFormat(String? locale) => _monthFormats.putIfAbsent(
  locale ?? '',
  () => DateFormat('MMM yyyy', locale),
);

DateFormat _shortMonthFormat(String? locale) => _shortMonthFormats.putIfAbsent(
  locale ?? '',
  () => DateFormat('MMM', locale),
);

String formatDayLabel(String isoDate, {String? locale}) {
  final date = MmtTime.parseDateTime(isoDate, '00:00');
  return date == null ? isoDate : _dayFormat(locale).format(date);
}

String formatShortDayLabel(String isoDate, {String? locale}) {
  final date = MmtTime.parseDateTime(isoDate, '00:00');
  return date == null ? isoDate : _shortDayFormat(locale).format(date);
}

String formatMonthLabel(String month, {String? locale}) {
  final date = MmtTime.parseMonth(month);
  return date == null ? month : _monthFormat(locale).format(date);
}

String formatShortMonthLabel(String month, {String? locale}) {
  final date = MmtTime.parseMonth(month);
  return date == null ? month : _shortMonthFormat(locale).format(date);
}

/// Renders an `HH:mm` value as a 12-hour clock label (`7:00 PM`).
///
/// Stored/API values stay on the 24-hour clock; only the UI uses AM/PM.
String formatClockTime(String time) {
  final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(time);
  if (match == null) return time;

  final hour = int.parse(match.group(1)!);
  final minute = match.group(2)!;
  if (hour > 23) return time;

  final suffix = hour < 12 ? 'AM' : 'PM';
  final hour12 = hour % 12 == 0 ? 12 : hour % 12;
  return '$hour12:$minute $suffix';
}

String formatTimeRange(String startTime, String endTime) =>
    '${formatClockTime(startTime)} – ${formatClockTime(endTime)}';

String formatMmk(int amount) => '${_numberFormat.format(amount)} ကျပ်';

final Map<String, DateFormat> _syncDateFormats = {};

/// Timestamps are stored in UTC; display them on the Myanmar clock.
String formatSyncTimestamp(DateTime timestamp, {String? locale}) {
  final format = _syncDateFormats.putIfAbsent(
    locale ?? '',
    () => DateFormat('d MMM', locale),
  );
  final local = timestamp.toUtc().add(MmtTime.offset);
  return '${format.format(local)}, ${formatClockTime(MmtTime.timeString(local))}';
}

String shiftDate(String isoDate, int days) {
  final date = MmtTime.parseDateTime(isoDate, '00:00');
  if (date == null) return isoDate;
  return MmtTime.dateString(date.add(Duration(days: days)));
}
