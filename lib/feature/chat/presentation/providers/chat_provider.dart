import 'package:flutter/material.dart';
import '../../../../core/ws/ws_service.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/usecases/get_messages_usecase.dart';

class ChatProvider extends ChangeNotifier {
  final GetMessagesUseCase getUseCase;
  final WsService ws;

  List<ChatMessageEntity> messages = [];
  bool loading = false;

  ChatProvider({required this.getUseCase, required this.ws});

  // =====================================================
  // 📌 Cargar historial de mensajes
  // =====================================================
  Future<void> loadMessages(String chatUuid) async {
    loading = true;
    notifyListeners();

    try {
      final raw = await getUseCase(chatUuid);

      // Evitar duplicados
      final unique = <String, ChatMessageEntity>{};
      for (var m in raw) {
        unique[m.id] = m;
      }

      messages = unique.values.toList();
      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } catch (_) {}

    loading = false;
    notifyListeners();
  }

  // =====================================================
  // 🔵 Agregar mensaje en tiempo real (WS)
  // =====================================================
  void addRealtimeMessage(ChatMessageEntity msg) {
    final exists = messages.any((m) => m.id == msg.id);

    if (!exists) {
      messages.add(msg);
      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      notifyListeners();
    }
  }

  // =====================================================
  // 🧹 Limpiar chat (si lo necesitas)
  // =====================================================
  void clear() {
    messages.clear();
    notifyListeners();
  }
}
