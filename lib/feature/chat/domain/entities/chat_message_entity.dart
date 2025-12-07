class ChatMessageEntity {
  final String id;
  final String chatUuid;
  final String driverUuid;
  final String mechanicUuid;
  final String senderType; // 'driver' | 'mechanic'
  final String message;
  final DateTime createdAt;

  ChatMessageEntity({
    required this.id,
    required this.chatUuid,
    required this.driverUuid,
    required this.mechanicUuid,
    required this.senderType,
    required this.message,
    required this.createdAt,
  });
}
