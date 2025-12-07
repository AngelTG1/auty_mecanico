import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:auty_mecanico/core/services/secure_storage_service.dart';

import '../providers/mechanic_comment_provider.dart';
import '../widgets/evolution_chart_widget.dart';
import '../widgets/evolution_record_card.dart';

class MechanicEvolutionPage extends StatefulWidget {
  const MechanicEvolutionPage({super.key});

  @override
  State<MechanicEvolutionPage> createState() => _MechanicEvolutionPageState();
}

class _MechanicEvolutionPageState extends State<MechanicEvolutionPage> {
  bool initialized = false;
  int? selectedIndex;
  final ScrollController _listCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _safeLoad();
  }

  /// ✅ Carga segura
  Future<void> _safeLoad() async {
    final mechanicUuid = await SecureStorageService.read("mechanicUuid");

    if (!mounted) return;

    if (mechanicUuid != null) {
      await context.read<MechanicCommentProvider>().loadEvolution(mechanicUuid);
    }

    if (!mounted) return;
    setState(() => initialized = true);
  }

  /// ✅ Liberar memoria
  @override
  void dispose() {
    _listCtrl.dispose();
    super.dispose();
  }

  /// ✅ Selección desde gráfica
  void _onPointSelected(int index) {
    if (!mounted) return;

    setState(() => selectedIndex = index);

    final targetOffset = (index * 160).toDouble();
    if (_listCtrl.hasClients) {
      _listCtrl.animateTo(
        targetOffset.clamp(0.0, _listCtrl.position.maxScrollExtent),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MechanicCommentProvider>();

    if (!initialized || provider.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final evo = provider.evolution;

    if (evo.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No hay historial de evolución")),
      );
    }

    final inicio = (evo.first["promedio_sentimiento"] as num).toDouble();
    final fin = (evo.last["promedio_sentimiento"] as num).toDouble();

    final tendencia = fin > inicio
        ? "Tendencia positiva"
        : fin < inicio
        ? "Tendencia negativa"
        : "Tendencia estable";

    final tendenciaColor = fin > inicio
        ? Colors.green
        : fin < inicio
        ? Colors.red
        : Colors.orange;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ✅ HEADER CON REGRESO A HOME
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new),
                    color: const Color(0xFF1E329D),
                    onPressed: () {
                      // ✅ REGRESA DIRECTO A HOME
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "Evolución de desempeño",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E329D),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              Text(
                "Seguimiento del promedio de satisfacción de tus servicios",
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),

              const SizedBox(height: 14),

              /// ✅ TARJETA RESUMEN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Tendencia actual",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tendencia,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: tendenciaColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Inicio: ${inicio.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Actual: ${fin.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E329D),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              /// ✅ GRÁFICA
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: EvolutionChartWidget(
                  evo: evo,
                  onPointTap: _onPointSelected,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Registros de evaluación",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    "${evo.length} registros",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// ✅ LISTA
              Expanded(
                child: ListView.separated(
                  controller: _listCtrl,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: evo.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final isSelected = selectedIndex == i;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFEAF0FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1E329D)
                              : Colors.grey.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Evaluación",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? const Color(0xFF1E329D)
                                      : Colors.black,
                                ),
                              ),
                              Text(
                                "Registro ${i + 1}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          EvolutionRecordCard(e: evo[i]),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
