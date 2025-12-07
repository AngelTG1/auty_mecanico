import 'package:flutter/material.dart';

class EvolutionRecordCard extends StatelessWidget {
  final dynamic e;

  const EvolutionRecordCard({super.key, required this.e});

  @override
  Widget build(BuildContext context) {
    Color color = e["cluster"] == 0
        ? Colors.green
        : e["cluster"] == 1
            ? Colors.orange
            : Colors.red;

    String calidad = e["cluster"] == 0
        ? "Alta"
        : e["cluster"] == 1
            ? "Media"
            : "Baja";

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.timeline, color: color),
        title: Text("Fecha: ${e["fecha"]}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Promedio: ${e["promedio_sentimiento"]}"),
            Text(
              "Cluster: $calidad",
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
