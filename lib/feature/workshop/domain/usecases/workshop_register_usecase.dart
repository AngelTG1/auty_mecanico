import '../repositories/workshop_repository.dart';

class WorkshopRegisterUseCase {
  final WorkshopRepository repository;

  WorkshopRegisterUseCase(this.repository);

  Future<bool> call({
    required String mechanicUuid,
    required String workshopName,
    required double latitude,
    required double longitude,
  }) {
    return repository.registerWorkshop(
      mechanicUuid: mechanicUuid,
      workshopName: workshopName,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
