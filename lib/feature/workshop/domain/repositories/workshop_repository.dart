import '../entities/workshop_entity.dart';

abstract class WorkshopRepository {
  // Registrar taller
  Future<bool> registerWorkshop({
    required String mechanicUuid,
    required String workshopName,
    required double latitude,
    required double longitude,
  });

  // Opcionales pero ya preparados
  Future<List<WorkshopEntity>> getAllWorkshops();
  Future<WorkshopEntity> getWorkshopById(String mechanicUuid);
}
