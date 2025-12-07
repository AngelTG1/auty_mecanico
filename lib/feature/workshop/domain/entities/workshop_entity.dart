class WorkshopEntity {
  final String mechanicUuid;
  final String workshopName;
  final double latitude;
  final double longitude;
  final String timestamp;

  // Datos extra cuando vengas de /workshops/full o /workshops/:id
  final String? certificateNumber;
  final String? userName;
  final String? userPhone;
  final String? userEmail;

  WorkshopEntity({
    required this.mechanicUuid,
    required this.workshopName,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.certificateNumber,
    this.userName,
    this.userPhone,
    this.userEmail,
  });
}
