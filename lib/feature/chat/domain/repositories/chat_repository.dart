import '../entities/chat_message_entity.dart';

abstract class ChatRepository {
  Future<List<ChatMessageEntity>> getMessages(String chatUuid);
  Future<void> sendMessage(Map<String, dynamic> body);
}
