import '../../core/utils/mm_time.dart';

/// Editable values submitted from the booking form.
class BookingInput {
  const BookingInput({
    required this.teamName,
    this.phone,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.deposit,
    this.note,
  });

  final String teamName;
  final String? phone;
  final String date;
  final String startTime;
  final String endTime;
  final int price;
  final int? deposit;
  final String? note;

  int get durationMinutes => MmtTime.minutesBetween(startTime, endTime) ?? 0;
}
