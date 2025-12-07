import 'package:flutter/material.dart';

class RecentCommentCard extends StatelessWidget {
  final dynamic c;

  const RecentCommentCard({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final toxicidad = (c["toxicidad"] ?? 0).toDouble();

    // 🎨 Color dinámico según toxicidad
    Color statusColor;
    IconData statusIcon;

    if (toxicidad < 0.3) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else if (toxicidad < 0.7) {
      statusColor = Colors.orange;
      statusIcon = Icons.error_outline;
    } else {
      statusColor = Colors.red;
      statusIcon = Icons.warning;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: statusColor.withOpacity(0.25), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 👤 Avatar
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.grey.shade200,
            child: ClipOval(
              child: Image.network(
                c["driver_photo"] ?? "",
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, size: 28),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // 📝 Contenido
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c["driver_name"] ?? "Conductor",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(c["texto"] ?? "", style: const TextStyle(fontSize: 14)),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      "${c['puntuacion']}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(width: 16),

                    // ☠ TOXICIDAD
                    Row(
                      children: [
                        Icon(Icons.warning_amber, size: 16, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          "${(toxicidad * 100).toStringAsFixed(1)}%",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // ✅ Icono de estado lateral
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 20),
          ),
        ],
      ),
    );
  }
}
