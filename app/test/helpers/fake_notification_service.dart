import 'package:soccer/core/notifications/local_notification_service.dart';

class CapturedNotification {
  const CapturedNotification({
    required this.id,
    required this.title,
    required this.body,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final String? payload;
}

class FakeLocalNotificationService implements LocalNotificationService {
  final List<CapturedNotification> shown = [];
  int initializeCalls = 0;

  @override
  Future<void> initialize() async {
    initializeCalls += 1;
  }

  @override
  Future<void> showOnlineBookingPending({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shown.add(
      CapturedNotification(id: id, title: title, body: body, payload: payload),
    );
  }

  @override
  Future<void> showPush({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shown.add(
      CapturedNotification(id: id, title: title, body: body, payload: payload),
    );
  }
}
