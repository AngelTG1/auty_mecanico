import 'dart:async';
import 'package:auty_mecanico/core/utils/app_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class IncomingRequestDialog extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const IncomingRequestDialog({
    super.key,
    required this.data,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<IncomingRequestDialog> createState() => _IncomingRequestDialogState();
}

class _IncomingRequestDialogState extends State<IncomingRequestDialog>
    with TickerProviderStateMixin {
  int seconds = 30;

  Timer? _countdownTimer;
  Timer? _soundTimer;

  final AudioPlayer _player = AudioPlayer();

  late AnimationController _timerController;
  late Animation<double> _timerScale;

  late AnimationController _barController;
  late Animation<double> _barValue;

  @override
  void initState() {
    super.initState();

    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _timerScale = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(parent: _timerController, curve: Curves.easeOutBack),
    );

    _barController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    );
    _barValue = Tween<double>(begin: 1, end: 0).animate(_barController);

    _barController.forward();
    _startCountdown();
    _startSoundRepeater();
  }

  void _startSoundRepeater() {
    _player.play(AssetSource("sounds/sonido.mp3"), volume: 1.0);

    _soundTimer = Timer.periodic(const Duration(seconds: 6), (_) async {
      await _player.stop();
      await _player.play(AssetSource("sounds/sonido.mp3"), volume: 1.0);
    });
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (seconds == 0) {
        _stopAll();
        widget.onReject();
        return;
      }

      setState(() {
        seconds--;
        _timerController.forward(from: 0);
      });
    });
  }

  void _stopAll() {
    _soundTimer?.cancel();
    _player.stop();
    _countdownTimer?.cancel();
    _barController.stop();
  }

  @override
  void dispose() {
    _stopAll();
    _timerController.dispose();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bp = AppBreakpoints(width);

    final double textFont = bp.responsive(small: 12, medium: 13.5, large: 15);
    final double sectionFont = bp.responsive(small: 14, medium: 15, large: 16);
    final double timerFont = bp.responsive(small: 17, medium: 20, large: 22);
    final double imageHeight = bp.responsive(
      small: 130,
      medium: 160,
      large: 190,
    );
    final double avatarSize = bp.responsive(small: 16, medium: 20, large: 24);
    final double padding = bp.responsive(small: 14, medium: 20, large: 26);
    final double buttonFont = bp.responsive(small: 14, medium: 15, large: 16);

    final vehicle = widget.data["vehicle"] ?? {};

    return FractionallySizedBox(
      heightFactor: bp.responsive(small: 0.85, medium: 0.90, large: 0.92),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18, left: 20, right: 20),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _barController,
                    builder: (context, child) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: _barValue.value,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: const AlwaysStoppedAnimation(
                          Color(0xFF3F51FF),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ScaleTransition(
                    scale: _timerScale,
                    child: Text(
                      "Tiempo restante: $seconds s",
                      style: TextStyle(
                        fontSize: timerFont,
                        color: const Color(0xFF3F51FF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              height: imageHeight,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/img/map_placeholder.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PERFIL CONDUCTOR
                    Row(
                      children: [
                        CircleAvatar(
                          radius: avatarSize,
                          backgroundImage:
                              vehicle["profileImage"] != null &&
                                  vehicle["profileImage"].toString().isNotEmpty
                              ? NetworkImage(vehicle["profileImage"])
                              : const AssetImage(
                                      "assets/img/user_placeholder.png",
                                    )
                                    as ImageProvider,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle["name"] ?? "Cliente",
                              style: TextStyle(
                                fontSize: sectionFont,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              vehicle["email"] ?? "correo@desconocido.com",
                              style: TextStyle(
                                fontSize: textFont,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _sectionTitle("Descripción del problema", sectionFont),
                    Text(widget.data["description"] ?? "Sin descripción"),

                    const SizedBox(height: 12),

                    _sectionTitle("Ubicación", sectionFont),
                    Text(widget.data["address"] ?? "Sin dirección"),

                    const SizedBox(height: 12),

                    _sectionTitle("Información del vehículo", sectionFont),
                    _rowInfo(
                      "Tipo",
                      vehicle["type"] ?? "Desconocido",
                      textFont,
                    ),
                    _rowInfo(
                      "Marca",
                      vehicle["brand"] ?? "Desconocido",
                      textFont,
                    ),
                    _rowInfo(
                      "Color",
                      vehicle["color"] ?? "Desconocido",
                      textFont,
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(padding * 0.7),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _stopAll();
                        widget.onAccept();
                      },
                      child: const Text("Aceptar"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _stopAll();
                        widget.onReject();
                      },
                      child: const Text("Cancelar"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, double fontSize) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
    ),
  );

  Widget _rowInfo(String title, String value, double fontSize) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(title)),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}
