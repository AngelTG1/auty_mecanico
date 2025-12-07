import 'package:auty_mecanico/feature/comments/presentation/pages/mechanic_evolution_page.dart';
import 'package:auty_mecanico/feature/comments/presentation/widgets/recent_comment_card.dart';
import 'package:auty_mecanico/feature/comments/presentation/widgets/stats_pie_chart_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/feature/comments/presentation/providers/mechanic_comment_provider.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  bool initialized = false;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mechanicUuid = await SecureStorageService.read("mechanicUuid");

    if (mechanicUuid != null) {
      await context.read<MechanicCommentProvider>().loadStats(mechanicUuid);
    }

    setState(() => initialized = true);
  }

  Future<void> _refresh() async {
    final mechanicUuid = await SecureStorageService.read("mechanicUuid");
    if (mechanicUuid != null) {
      await context.read<MechanicCommentProvider>().loadStats(mechanicUuid);
    }
  }

  Future<void> _onSegmentChanged(int value) async {
    setState(() => selectedIndex = value);

    // ✅ SOLO PROBABILIDAD
    if (value == 1) {
      final mechanicUuid = await SecureStorageService.read("mechanicUuid");
      final result = await context
          .read<MechanicCommentProvider>()
          .getRehireProbability(mechanicUuid!);

      if (!mounted) return;
      _showProbabilityDialog(result);
    }
  }

  // ─────────────────────────────────────────
  // ✅ MODAL PREMIUM DE PROBABILIDAD
  // ─────────────────────────────────────────
  void _showProbabilityDialog(Map<String, dynamic> result) {
    final estado = (result["estado"] ?? "").toString().toLowerCase();
    final prob = (result["probabilidad"] as num).toDouble();

    Color colorEstado;
    IconData icono;

    if (estado.contains("baja")) {
      colorEstado = Colors.red;
      icono = Icons.trending_down;
    } else if (estado.contains("media")) {
      colorEstado = Colors.orange;
      icono = Icons.trending_flat;
    } else {
      colorEstado = Colors.green;
      icono = Icons.trending_up;
    }

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  color: colorEstado.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, size: 36, color: colorEstado),
              ),

              const SizedBox(height: 14),

              const Text(
                "Probabilidad de Recontratación",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E329D),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: prob * 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (_, value, __) {
                  return Text(
                    "${value.toStringAsFixed(1)}%",
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      color: colorEstado,
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorEstado.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  result["estado"].toString().toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: colorEstado,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                result["mensaje"],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: colorEstado),
                  child: const Text("Entendido"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MechanicCommentProvider>();

    if (!initialized || provider.loading) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    final data = provider.stats;

    final double avgScore = (data?['promedio'] as num? ?? 0).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  "Estadísticas del Mecánico",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E329D),
                  ),
                ),

                const SizedBox(height: 16),

                // ✅ SEGMENTED SOLO CON RESUMEN Y PROBABILIDAD
                Container(
                  padding: const EdgeInsets.all(2),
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
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.bar_chart),
                        label: Text("Resumen"),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.analytics),
                        label: Text("Probabilidad"),
                      ),
                    ],
                    selected: {selectedIndex},
                    onSelectionChanged: (value) {
                      _onSegmentChanged(value.first);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                StatsPieChartWidget(
                  positivos: data!["positivos"],
                  neutrales: data["neutrales"],
                  negativos: data["negativos"],
                  avgScore: avgScore,
                ),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Comentarios recientes",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      "${data['total_comentarios']} comentarios",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Column(
                  children: (data["ultimos"] as List)
                      .map((c) => RecentCommentCard(c: c))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
