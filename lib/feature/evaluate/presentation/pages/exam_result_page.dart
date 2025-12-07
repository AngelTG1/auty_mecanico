import 'dart:async';
import 'package:auty_mecanico/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/exam_result_entity.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';

class ExamResultPage extends StatefulWidget {
  final ExamResultEntity result;

  const ExamResultPage({super.key, required this.result});

  @override
  State<ExamResultPage> createState() => _ExamResultPageState();
}

class _ExamResultPageState extends State<ExamResultPage> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );

    final approved = widget.result.score == 100;

    // ✅ SOLO CONFETTI SI APROBÓ
    if (approved) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _confettiController.play();
        }
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final approved = widget.result.score == 100;

    final headerColor = approved
        ? const Color(0xFF9B7BFF)
        : Colors.red.shade400;

    final gradientColors = approved
        ? const [Color(0xFF9B7BFF), Color(0xFF6B4EFF)]
        : [Colors.red.shade400, Colors.red.shade700];

    return Scaffold(
      backgroundColor: const Color(0xFFF3EEFF),
      body: SafeArea(
        child: Stack(
          children: [
            // 🎉 CONFETTI SOLO VISUAL
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.05,
                numberOfParticles: 30,
                minBlastForce: 10,
                maxBlastForce: 30,
                gravity: 0.2,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.purple,
                  Colors.orange,
                  Colors.pink,
                ],
              ),
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🏅 CABECERA
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: headerColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          "Resultado de Evaluación",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // 🏆 PUNTUACIÓN
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: gradientColors,
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Tu puntuación",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${widget.result.score}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 26),

                      // ✅ MENSAJE
                      Text(
                        approved ? "¡Felicidades!" : "Ups… fallaste 😕",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        approved
                            ? "Obtuviste 100 puntos. Ya puedes crear tu taller."
                            : "Obtuviste ${widget.result.score} puntos. Necesitas 100 para registrar tu taller.",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // ✅ BOTÓN PRINCIPAL
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () {
                            if (approved) {
                              context.go(AppRoutes.workshopRegister);
                            } else {
                              context.go(AppRoutes.evaluate);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: approved
                                ? const Color(0xFF2D1CCB)
                                : Colors.red.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            approved
                                ? "Crear mi Taller"
                                : "Volver a hacer examen",
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      // 🔙 BOTÓN SECUNDARIO
                      if (!approved) ...[
                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: () {
                            context.go(AppRoutes.home);
                          },
                          child: const Text(
                            "Cancelar y volver al inicio",
                            style: TextStyle(color: Colors.black45),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
