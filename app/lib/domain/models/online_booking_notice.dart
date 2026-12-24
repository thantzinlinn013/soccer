/// Persisted in-app notice shown only inside the Online booking screen when
/// the server auto-deletes a stale request from the owner list.
class OnlineBookingNotice {
  const OnlineBookingNotice({
    required this.id,
    required this.teamName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.deleteReason,
    required this.deletedAt,
    this.dismissedAt,
  });

  final String id;
  final String teamName;
  final String date;
  final String startTime;
  final String endTime;
  final String? deleteReason;
  final DateTime deletedAt;
  final DateTime? dismissedAt;

  bool get isDismissed => dismissedAt != null;
}
