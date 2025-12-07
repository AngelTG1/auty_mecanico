import '../../domain/entities/chat_message_entity.dart';

class ChatMessageModel extends ChatMessageEntity {
  ChatMessageModel({
    required super.id,
    required super.chatUuid,
    required super.driverUuid,
    required super.mechanicUuid,
    required super.senderType,
    required super.message,
    required super.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json["id"].toString(),

      // Backend usa camelCase, NO snake_case
      chatUuid: json["chatUuid"],
      driverUuid: json["driverUuid"],
      mechanicUuid: json["mechanicUuid"],
      senderType: json["senderType"],
      message: json["message"],

      createdAt: DateTime.parse(json["createdAt"]),
    );
  }
}
