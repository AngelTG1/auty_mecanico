import '../repositories/chat_repository.dart';

class SendMessageUseCase {
  final ChatRepository repo;

  SendMessageUseCase(this.repo);

  Future<void> call(Map<String, dynamic> body) {
    return repo.sendMessage(body);
  }
}
