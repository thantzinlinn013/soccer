/// One message in the owner's private support thread with the platform admin.
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.ownerId,
    required this.sender,
    required this.body,
    required this.createdAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: json['id'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      sender: json['sender'] as String? ?? 'owner',
      body: json['body'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String id;
  final String ownerId;

  /// `owner` | `admin`.
  final String sender;
  final String body;
  final DateTime createdAt;

  bool get isAdmin => sender == 'admin';
}
