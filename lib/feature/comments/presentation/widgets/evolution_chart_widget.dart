import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class EvolutionChartWidget extends StatelessWidget {
  final List<dynamic> evo;
  final Function(int index)? onPointTap;

  const EvolutionChartWidget({super.key, required this.evo, this.onPointTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 340,
      child: Row(
        children: [
          // ───────── EJE IZQUIERDO
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (i) {
              final value = 1 - i * 0.2;
              return SizedBox(
                height: 48,
                child: Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(width: 12),

          // ───────── GRÁFICA
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: evo.length * 110,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: 1,

                    // ───────── ZONAS DE CALIDAD
                    rangeAnnotations: RangeAnnotations(
                      horizontalRangeAnnotations: [
                        HorizontalRangeAnnotation(
                          y1: 0,
                          y2: 0.45,
                          color: Colors.red.withOpacity(0.08),
                        ),
                        HorizontalRangeAnnotation(
                          y1: 0.45,
                          y2: 0.75,
                          color: Colors.orange.withOpacity(0.08),
                        ),
                        HorizontalRangeAnnotation(
                          y1: 0.75,
                          y2: 1,
                          color: Colors.green.withOpacity(0.08),
                        ),
                      ],
                    ),

                    // ───────── GRID
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      ),
                    ),

                    // ───────── TÍTULOS
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          reservedSize: 42,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            if (i < 0 || i >= evo.length) {
                              return const SizedBox.shrink();
                            }

                            final fechaRaw = evo[i]["fecha"]?.toString() ?? "";

                            final label = fechaRaw.length >= 5
                                ? fechaRaw.substring(5)
                                : fechaRaw;

                            return Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Transform.rotate(
                                angle: -0.6,
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),

                    // ───────── TOUCH + CALLBACK
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchCallback: (event, response) {
                        if (response == null ||
                            response.lineBarSpots == null ||
                            response.lineBarSpots!.isEmpty)
                          return;

                        final index = response.lineBarSpots!.first.x.toInt();

                        if (onPointTap != null &&
                            index >= 0 &&
                            index < evo.length) {
                          onPointTap!(index);
                        }
                      },

                      touchTooltipData: LineTouchTooltipData(
                        tooltipBgColor: Colors.black87,
                        tooltipRoundedRadius: 10,
                        getTooltipItems: (spots) {
                          return spots.map((spot) {
                            final i = spot.x.toInt();
                            final e = evo[i];

                            final cluster = e["cluster"];
                            String calidad;

                            if (cluster == 0) {
                              calidad = "Alta";
                            } else if (cluster == 1) {
                              calidad = "Media";
                            } else {
                              calidad = "Baja";
                            }

                            final score = (e["promedio_sentimiento"] as num)
                                .toDouble()
                                .toStringAsFixed(2);

                            return LineTooltipItem(
                              "${e["fecha"]}\n"
                              "Promedio: $score\n"
                              "Calidad: $calidad",
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),

                    // ───────── LÍNEAS
                    lineBarsData: [
                      // 🔵 PRINCIPAL
                      LineChartBarData(
                        spots: List.generate(
                          evo.length,
                          (i) => FlSpot(
                            i.toDouble(),
                            (evo[i]["promedio_sentimiento"] as num).toDouble(),
                          ),
                        ),
                        isCurved: true,
                        barWidth: 4,
                        isStrokeCapRound: true,
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade700, Colors.blue.shade300],
                        ),
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) {
                            final cluster = evo[index]["cluster"];
                            final color = cluster == 0
                                ? Colors.green
                                : cluster == 1
                                ? Colors.orange
                                : Colors.red;

                            return FlDotCirclePainter(
                              radius: 6,
                              color: color,
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              Colors.blue.withOpacity(0.25),
                              Colors.blue.withOpacity(0.05),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),

                      // 🟣 PROMEDIO GENERAL
                      LineChartBarData(
                        spots: List.generate(
                          evo.length,
                          (i) => FlSpot(i.toDouble(), _promedioGeneral(evo)),
                        ),
                        isCurved: true,
                        barWidth: 2,
                        dashArray: [6, 6],
                        color: Colors.purple.withOpacity(0.8),
                        dotData: FlDotData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _promedioGeneral(List<dynamic> evo) {
    if (evo.isEmpty) return 0;
    double total = 0;

    for (final e in evo) {
      total += (e["promedio_sentimiento"] as num).toDouble();
    }

    return total / evo.length;
  }
}
