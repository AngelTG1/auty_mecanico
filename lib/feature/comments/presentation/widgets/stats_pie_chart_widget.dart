import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StatsPieChartWidget extends StatelessWidget {
  final int positivos;
  final int neutrales;
  final int negativos;
  final double avgScore;

  const StatsPieChartWidget({
    super.key,
    required this.positivos,
    required this.neutrales,
    required this.negativos,
    required this.avgScore,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Row(
        children: [
          // ===== GRÁFICA =====
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 5,
                    centerSpaceRadius: 75,
                    startDegreeOffset: -90,
                    sections: [
                      PieChartSectionData(
                        value: positivos.toDouble(),
                        color: Colors.purple,
                        radius: 18,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: neutrales.toDouble(),
                        color: Colors.orange,
                        radius: 28,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: negativos.toDouble(),
                        color: Colors.blue,
                        radius: 22,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),

                // 🔥 TEXTO CENTRO
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (avgScore * 10).toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E329D),
                      ),
                    ),
                    const Text(
                      "Score",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 18),

          // ===== LEYENDA =====
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legendItem(Colors.purple, "Positivos", positivos),
              const SizedBox(height: 14),
              _legendItem(Colors.orange, "Neutrales", neutrales),
              const SizedBox(height: 14),
              _legendItem(Colors.blue, "Negativos", negativos),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String title, int value) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 13)),
            Text(
              "$value",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
