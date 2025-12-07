import '../../domain/entities/workshop_entity.dart';

class WorkshopModel extends WorkshopEntity {
  WorkshopModel({
    required super.mechanicUuid,
    required super.workshopName,
    required super.latitude,
    required super.longitude,
    required super.timestamp,
    super.certificateNumber,
    super.userName,
    super.userPhone,
    super.userEmail,
  });

  // Para respuestas de /workshops/full y /workshops/:mechanicUuid
  factory WorkshopModel.fromJson(Map<String, dynamic> json) {
    return WorkshopModel(
      mechanicUuid: json['mechanicUuid'] ?? '',
      workshopName: json['workshopName'] ?? '',
      latitude: (json['lat'] ?? 0).toDouble(),
      longitude: (json['lng'] ?? 0).toDouble(),
      timestamp: json['timestamp'] ?? '',
      certificateNumber: json['mechanic']?['certificateNumber'],
      userName: json['user']?['name'],
      userPhone: json['user']?['phone'],
      userEmail: json['user']?['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mechanicUuid': mechanicUuid,
      'workshopName': workshopName,
      'lat': latitude,
      'lng': longitude,
      'timestamp': timestamp,
      'mechanic': {
        'certificateNumber': certificateNumber,
      },
      'user': {
        'name': userName,
        'phone': userPhone,
        'email': userEmail,
      },
    };
  }
}
