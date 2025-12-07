import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/ws/ws_service.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../providers/chat_provider.dart';

class ChatPage extends StatefulWidget {
  final String chatUuid;
  final String driverUuid;
  final String mechanicUuid;

  const ChatPage({
    super.key,
    required this.chatUuid,
    required this.driverUuid,
    required this.mechanicUuid,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  late VoidCallback _wsListener;
  late WsService ws;

  @override
  void initState() {
    super.initState();

    ws = context.read<WsService>();
    final chatProvider = context.read<ChatProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await chatProvider.loadMessages(widget.chatUuid);
      _scrollToBottom();
    });

    _wsListener = () {
      final incoming = ws.lastChatMessage;
      if (incoming == null) return;

      if (incoming["chat_uuid"] != widget.chatUuid &&
          incoming["chatUuid"] != widget.chatUuid) {
        return;
      }

      try {
        final message = ChatMessageEntity(
          id: incoming["id"].toString(),
          chatUuid: incoming["chat_uuid"] ?? incoming["chatUuid"],
          driverUuid: incoming["driver_uuid"] ?? incoming["driverUuid"],
          mechanicUuid: incoming["mechanic_uuid"] ?? incoming["mechanicUuid"],
          senderType: incoming["sender_type"] ?? incoming["senderType"],
          message: incoming["message"],
          createdAt: DateTime.parse(
            incoming["created_at"] ?? incoming["createdAt"],
          ),
        );

        chatProvider.addRealtimeMessage(message);
        _scrollToBottom();
      } catch (e) {
        debugPrint("❌ Error parseando mensaje: $e");
      }
    };

    ws.addListener(_wsListener);
  }

  @override
  void dispose() {
    ws.removeListener(_wsListener);
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    final localMessage = ChatMessageEntity(
      id: "temp_${DateTime.now().millisecondsSinceEpoch}",
      chatUuid: widget.chatUuid,
      driverUuid: widget.driverUuid,
      mechanicUuid: widget.mechanicUuid,
      senderType: "mechanic",
      message: text,
      createdAt: DateTime.now(),
    );

    context.read<ChatProvider>().addRealtimeMessage(localMessage);
    ws.sendChatMessage(
      chatUuid: widget.chatUuid,
      driverUuid: widget.driverUuid,
      mechanicUuid: widget.mechanicUuid,
      senderType: "mechanic",
      message: text,
    );

    _msgCtrl.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildConnectionStatus(),

            Expanded(
              child: Consumer<ChatProvider>(
                builder: (_, chat, __) {
                  if (chat.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final msgs = chat.messages;

                  return ListView.builder(
                    controller: _scrollCtrl,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    itemCount: msgs.length,
                    itemBuilder: (_, i) {
                      final m = msgs[msgs.length - 1 - i];
                      final isMine = m.senderType == "mechanic";

                      return Align(
                        alignment: isMine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.only(
                            top: 6,
                            bottom: 10,
                            left: isMine ? 70 : 10,
                            right: isMine ? 10 : 70,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.72,
                          ),
                          decoration: BoxDecoration(
                            gradient: isMine
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF235EE8),
                                      Color(0xFF1B3FCC),
                                    ],
                                  )
                                : null,
                            color:
                                isMine ? null : const Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.message,
                                style: TextStyle(
                                  color: isMine
                                      ? Colors.white
                                      : Colors.black87,
                                  fontSize: 15,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  _formatTime(m.createdAt),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isMine
                                        ? Colors.white70
                                        : Colors.black45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  // ───────── HEADER PROFESIONAL COMO CONDUCTOR
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF235EE8), Color(0xFF1B3FCC)],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(22),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Icon(Icons.directions_car, color: Color(0xFF235EE8)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Chat con el conductor",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────── ESTADO DE CONEXIÓN
  Widget _buildConnectionStatus() {
    return Consumer<WsService>(
      builder: (_, ws, __) {
        if (!ws.connected) {
          return Container(
            width: double.infinity,
            color: Colors.orange.shade100,
            padding: const EdgeInsets.all(8),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber, size: 18, color: Colors.orange),
                SizedBox(width: 8),
                Text("Sin conexión en tiempo real"),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // ───────── INPUT PREMIUM
  Widget _buildMessageInput() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _msgCtrl,
                decoration: InputDecoration(
                  hintText: "Escribe un mensaje...",
                  filled: true,
                  fillColor: const Color(0xFFF1F3F6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: BorderSide.none,
                  ),
                ),
                maxLines: null,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF235EE8), Color(0xFF1B3FCC)],
                  ),
                ),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }
}
