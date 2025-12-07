import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {
  AuthModel({
    required super.uuid,
    required super.mechanicUuid,
    required super.certificateNumber,
    required super.name,
    required super.email,
    required super.phone,
    required super.token,
    required super.profileImage,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    String extract(dynamic v) {
      if (v == null) return "";
      if (v is String) return v;
      if (v is Map && v.containsKey('value')) return v["value"].toString();
      return v.toString();
    }

    final user = json["user"] ?? {};

    return AuthModel(
      uuid: extract(json['uuid']),
      mechanicUuid: extract(
        json['mechanicUuid'] ??
            json['mechanic_uuid'] ??
            user["mechanicUuid"] ??
            "",
      ),
      certificateNumber: extract(
        json['certificateNumber'] ?? user["certificateNumber"] ?? "",
      ),
      name: extract(json['name'] ?? user["name"]),
      email: extract(json['email'] ?? user["email"]),
      phone: extract(json['phone'] ?? user["phone"]),
      token: extract(json['token']),

      // FOTO PERFIL
      profileImage: extract(
        json['imageUrl'] ?? json['profileImage'] ?? user["profileImage"] ?? "",
      ),
    );
  }
}
