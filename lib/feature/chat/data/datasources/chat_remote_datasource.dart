import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/http/api_constants.dart';
import '../models/chat_message_model.dart';

class ChatRemoteDataSource {
  final String baseUrl = ApiConstants.chat; // http://IP/API/v1/m/chats

  Future<List<ChatMessageModel>> getMessages(String chatUuid) async {
    final res = await http.get(Uri.parse("$baseUrl/$chatUuid"));

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);

      // Soporta:
      // 1) [{...},{...}]
      // 2) { messages: [...] }

      if (decoded is List) {
        return decoded.map((e) => ChatMessageModel.fromJson(e)).toList();
      }

      if (decoded is Map && decoded["messages"] is List) {
        return (decoded["messages"] as List)
            .map((e) => ChatMessageModel.fromJson(e))
            .toList();
      }

      throw Exception("Formato desconocido en mensajes");
    }

    throw Exception("Error obteniendo mensajes");
  }

  Future<void> sendMessage(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse("$baseUrl/send"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (res.statusCode != 201) {
      throw Exception("Error enviando mensaje");
    }
  }
}
