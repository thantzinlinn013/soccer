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

String formatTimeRange(String startTime, String endTime) =>
    '$startTime – $endTime';

String formatMmk(int amount) => '${_numberFormat.format(amount)} ကျပ်';

final Map<String, DateFormat> _syncTimeFormats = {};

/// Timestamps are stored in UTC; display them on the Myanmar clock.
String formatSyncTimestamp(DateTime timestamp, {String? locale}) {
  final format = _syncTimeFormats.putIfAbsent(
    locale ?? '',
    () => DateFormat('d MMM, HH:mm', locale),
  );
  return format.format(timestamp.toUtc().add(MmtTime.offset));
}

String shiftDate(String isoDate, int days) {
  final date = MmtTime.parseDateTime(isoDate, '00:00');
  if (date == null) return isoDate;
  return MmtTime.dateString(date.add(Duration(days: days)));
}
