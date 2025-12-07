class MechanicCommentEntity {
  final String texto;
  final String sentimiento;
  final double puntuacion;
  final double toxicidad;
  final String driverName; // ✅ NO SE QUITA
  final String driverPhoto;
  final String createdAt;

  MechanicCommentEntity({
    required this.texto,
    required this.sentimiento,
    required this.puntuacion,
    required this.toxicidad,
    required this.driverName, // ✅ SIGUE
    required this.driverPhoto,
    required this.createdAt,
  });
}
