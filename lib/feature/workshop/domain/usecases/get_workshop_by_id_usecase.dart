import '../repositories/workshop_repository.dart';
import '../entities/workshop_entity.dart';

class GetWorkshopByIdUseCase {
  final WorkshopRepository repository;

  GetWorkshopByIdUseCase(this.repository);

  Future<WorkshopEntity> call(String mechanicUuid) {
    return repository.getWorkshopById(mechanicUuid);
  }
}
