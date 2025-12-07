// lib/feature/auth/domain/entities/auth_entity.dart
class AuthEntity {
  final String uuid;
  final String mechanicUuid;
  final String certificateNumber; 
  final String name;
  final String email;
  final String phone;
  final String token;
  final String? profileImage;

  AuthEntity({
    required this.uuid,
    required this.mechanicUuid,
    required this.certificateNumber,
    required this.name,
    required this.email,
    required this.phone,
    required this.token,
    required this.profileImage,
  });
}
