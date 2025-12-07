import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mechanic_comment_provider.dart';
import '../pages/mechanic_evolution_page.dart';

class MechanicDashboardPage extends StatefulWidget {
  final String mechanicUuid;

  const MechanicDashboardPage({super.key, required this.mechanicUuid});

  @override
  State<MechanicDashboardPage> createState() => _MechanicDashboardPageState();
}

class _MechanicDashboardPageState extends State<MechanicDashboardPage> {
  bool initialized = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await context.read<MechanicCommentProvider>().loadStats(
      widget.mechanicUuid,
    );

    setState(() => initialized = true);
  }

  Future<void> _refresh() async {
    await context.read<MechanicCommentProvider>().loadStats(
      widget.mechanicUuid,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MechanicCommentProvider>();

    if (!initialized || provider.loading || provider.stats == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final data = provider.stats!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard de Comentarios"),
        backgroundColor: const Color(0xFF1E329D),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================
              // 📊 RESUMEN GENERAL
              // =========================
              Text(
                "Total comentarios: ${data['total_comentarios']}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text("✅ Positivos: ${data['positivos']}"),
              Text("➖ Neutrales: ${data['neutrales']}"),
              Text("❌ Negativos: ${data['negativos']}"),
              const SizedBox(height: 10),
              Text(
                "Promedio ⭐: ${(data['promedio'] as num).toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 18),
              ),

              const SizedBox(height: 20),

              // =========================
              // 🔘 BOTONES DE ANÁLISIS
              // =========================
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.auto_graph),
                      label: const Text("Probabilidad"),
                      onPressed: () async {
                        final result = await context
                            .read<MechanicCommentProvider>()
                            .getRehireProbability(widget.mechanicUuid);

                        if (!mounted) return;

                        showDialog(
                          context: context,
                          builder: (_) {
                            final estado = (result["estado"] ?? "")
                                .toString()
                                .toLowerCase();
                            final prob = (result["probabilidad"] as num)
                                .toDouble();

                            // 🎨 COLOR DINÁMICO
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

                            return Dialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(22),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // ───────── ICONO
                                    Container(
                                      height: 64,
                                      width: 64,
                                      decoration: BoxDecoration(
                                        color: colorEstado.withOpacity(0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        icono,
                                        size: 36,
                                        color: colorEstado,
                                      ),
                                    ),

                                    const SizedBox(height: 14),

                                    // ───────── TÍTULO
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

                                    // ───────── PORCENTAJE PRINCIPAL
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: prob * 100),
                                      duration: const Duration(
                                        milliseconds: 900,
                                      ),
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

                                    // ───────── BADGE DE ESTADO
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
                                        result["estado"]
                                            .toString()
                                            .toUpperCase(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1,
                                          color: colorEstado,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 14),

                                    // ───────── MENSAJE
                                    Text(
                                      result["mensaje"],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.4,
                                        color: Colors.black87,
                                      ),
                                    ),

                                    const SizedBox(height: 22),

                                    // ───────── BOTÓN
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: colorEstado,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          "Entendido",
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.timeline),
                      label: const Text("Evolución"),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MechanicEvolutionPage(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // =========================
              // 💬 ÚLTIMOS COMENTARIOS
              // =========================
              const Text(
                "Últimos comentarios",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data["ultimos"].length,
                itemBuilder: (context, i) {
                  final c = data["ultimos"][i];
                  final toxicidad = (c["toxicidad"] ?? 0).toDouble();

                  Color sentimentColor = c["sentimiento"] == "positivo"
                      ? Colors.green
                      : c["sentimiento"] == "neutral"
                      ? Colors.blue
                      : Colors.red;

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey.shade200,
                        child: ClipOval(
                          child: Image.network(
                            c["driver_photo"] ?? "",
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.person),
                          ),
                        ),
                      ),
                      title: Text(
                        c["driver_name"] ?? "Conductor",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c["texto"] ?? ""),
                          const SizedBox(height: 6),
                          Text("⭐ Puntuación: ${c['puntuacion']}"),
                          Text(
                            "☠ Toxicidad: ${(toxicidad * 100).toStringAsFixed(1)}%",
                            style: TextStyle(
                              color: toxicidad > 0.7
                                  ? Colors.red
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (toxicidad > 0.7)
                            const Text(
                              "⚠ Comentario altamente tóxico",
                              style: TextStyle(color: Colors.red),
                            ),
                        ],
                      ),
                      trailing: Text(
                        (c["sentimiento"] ?? "").toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: sentimentColor,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
