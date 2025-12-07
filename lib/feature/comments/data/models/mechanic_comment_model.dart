import '../../domain/entities/mechanic_comment_entity.dart';

class MechanicCommentModel extends MechanicCommentEntity {
  MechanicCommentModel({
    required super.texto,
    required super.sentimiento,
    required super.puntuacion,
    required super.toxicidad,
    required super.driverName,
    required super.driverPhoto,
    required super.createdAt,
  });

  factory MechanicCommentModel.fromJson(Map<String, dynamic> json) {
    return MechanicCommentModel(
      texto: json["texto"],
      sentimiento: json["sentimiento"],
      puntuacion: (json["puntuacion"] ?? 0).toDouble(),
      toxicidad: (json["toxicidad"] ?? 0).toDouble(),
      driverName: json["driver_name"] ?? "Usuario", // ✅ AQUÍ ESTÁ EL NOMBRE
      driverPhoto: json["driver_photo"] ?? "",
      createdAt: json["created_at"] ?? "",
    );
  }
}

