import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';

class WsService extends ChangeNotifier {
  // 🔥 SINGLETON
  static final WsService instance = WsService._internal();
  WsService._internal();
  factory WsService() => instance;

  WebSocketChannel? _channel;
  bool connected = false;
  bool manuallyClosed = false;
  bool internetAvailable = true;

  String? lastUsedUuid;

  Map<String, dynamic>? incomingRequest;
  final List<Map<String, dynamic>> pendingRequests = [];

  Map<String, dynamic>? lastChatMessage;

  final AudioPlayer _player = AudioPlayer();

  Future<void> stopSound() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  // ========================================================
  // 🚀 CONEXIÓN DEL MECÁNICO
  // ========================================================
  void connectAsMechanic(String mechanicUuid) {
    if (connected) return;

    manuallyClosed = false;
    internetAvailable = true;
    lastUsedUuid = mechanicUuid;

    print("🔵 Conectando WebSocket MECÁNICO → $mechanicUuid");

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse("wss://auty-microservices-production.up.railway.app"),
        // Uri.parse("ws://192.168.1.69:3000"),
      );

      _channel!.sink.add(
        jsonEncode({"type": "register", "uuid": mechanicUuid}),
      );

      connected = true;
      notifyListeners();
      print("🟢 WS conectado");

      _listenChannel();
    } catch (e) {
      print("❌ Error al conectar WS: $e");
      _reconnectLater();
    }
  }

  // ========================================================
  // 🔵 LISTENER GENERAL
  // ========================================================
  void _listenChannel() {
    _channel!.stream.listen(
      (event) async {
        final msg = jsonDecode(event);
        print("📩 WS recibido: $msg");

        switch (msg["type"]) {
          // ========================================================
          // 🟦 NUEVA SOLICITUD → ENRIQUECER CON DATOS DEL CONDUCTOR
          // ========================================================
          case "new_request":
            print("📨 Nueva solicitud. Cargando datos del conductor...");

            final data = msg["data"];
            final driverUuid = data["driverUuid"];

            try {
              final res = await Dio().get(
                "https://auty-microservices-production.up.railway.app/API/v1/u/users/$driverUuid",
              );

              final user = res.data;

              print("✔ Datos del conductor: $user");

              incomingRequest = {
                "type": "new_request",
                "data": {
                  ...data,
                  "driverName": user["name"]["value"],
                  "driverEmail": user["email"]["value"],
                  "driverImage": user["profileImage"]["value"],
                },
              };
            } catch (e) {
              print("❌ ERROR cargando datos del conductor: $e");
              incomingRequest = msg;
            }

            notifyListeners();
            break;

          // ========================================================
          case "pending_request":
            pendingRequests.add(msg["data"]);
            incomingRequest = msg;
            notifyListeners();
            break;

          // ========================================================
          // 💬 CHAT — NORMALIZACIÓN DE MENSAJE
          // ========================================================
          case "chat_message":
            final data = msg["data"];

            lastChatMessage = {
              "id": data["id"].toString(),
              "chatUuid": data["chatUuid"] ?? data["chat_uuid"],
              "driverUuid": data["driverUuid"] ?? data["driver_uuid"],
              "mechanicUuid": data["mechanicUuid"] ?? data["mechanic_uuid"],
              "senderType": data["senderType"] ?? data["sender_type"],
              "message": data["message"],
              "createdAt":
                  data["createdAt"] ??
                  data["created_at"] ??
                  DateTime.now().toIso8601String(),
            };

            notifyListeners();
            break;
        }
      },

      onError: (err) {
        print("❌ WS Error: $err");
        connected = false;
        notifyListeners();
        _reconnectLater();
      },

      onDone: () {
        print("🔴 WS Cerrado");
        connected = false;
        notifyListeners();

        if (!manuallyClosed && internetAvailable) {
          _reconnectLater();
        }
      },
    );
  }

  // ========================================================
  // NO INTERNET → PAUSA WS
  // ========================================================
  void pauseForNoInternet() {
    if (!connected) return;

    internetAvailable = false;

    try {
      _channel?.sink.close();
    } catch (_) {}

    _channel = null;
    connected = false;
    notifyListeners();
  }

  void resumeAfterInternet() {
    if (internetAvailable) return;

    internetAvailable = true;

    if (lastUsedUuid != null && !connected) {
      connectAsMechanic(lastUsedUuid!);
    }
  }

  // ========================================================
  // REINTENTAR RECONEXIÓN
  // ========================================================
  void _reconnectLater() {
    if (manuallyClosed || !internetAvailable) return;

    Future.delayed(const Duration(seconds: 3), () {
      if (!connected && lastUsedUuid != null && internetAvailable) {
        connectAsMechanic(lastUsedUuid!);
      }
    });
  }

  // ========================================================
  // 🔵 ACEPTAR REQUEST
  // ========================================================
  void acceptRequest(
    String requestUuid,
    String mechanicUuid,
    String driverUuid,
  ) {
    if (_channel == null) return;

    _channel!.sink.add(
      jsonEncode({
        "type": "accept_request",
        "requestUuid": requestUuid,
        "mechanicUuid": mechanicUuid,
        "driverUuid": driverUuid,
      }),
    );

    pendingRequests.removeWhere((e) => e["uuid"] == requestUuid);
    stopSound();
  }

  // ========================================================
  // 🔵 RECHAZAR REQUEST
  // ========================================================
  void rejectRequest(
    String requestUuid,
    String mechanicUuid,
    String driverUuid,
  ) {
    if (_channel == null) return;

    _channel!.sink.add(
      jsonEncode({
        "type": "reject_request",
        "requestUuid": requestUuid,
        "mechanicUuid": mechanicUuid,
        "driverUuid": driverUuid,
      }),
    );

    pendingRequests.removeWhere((e) => e["uuid"] == requestUuid);
    stopSound();
  }

  // ========================================================
  // 💬 ENVIAR MENSAJE DE CHAT
  // ========================================================
  void sendChatMessage({
    required String chatUuid,
    required String driverUuid,
    required String mechanicUuid,
    required String senderType,
    required String message,
  }) {
    if (_channel == null) return;

    final msg = {
      "type": "chat_message",
      "data": {
        "chatUuid": chatUuid,
        "driverUuid": driverUuid,
        "mechanicUuid": mechanicUuid,
        "senderType": senderType,
        "message": message,
        "timestamp": DateTime.now().toIso8601String(),
      },
    };

    print("📤 MECÁNICO envía chat → $msg");

    _channel!.sink.add(jsonEncode(msg));
  }

  // ========================================================
  void clearIncoming() {
    incomingRequest = null;
    notifyListeners();
  }

  // ========================================================
  // 🔴 DESCONECTAR WS
  // ========================================================
  void disconnect() {
    manuallyClosed = true;
    internetAvailable = true;

    try {
      _channel?.sink.close(ws_status.normalClosure);
    } catch (_) {}

    _channel = null;
    connected = false;
    notifyListeners();
  }
}
