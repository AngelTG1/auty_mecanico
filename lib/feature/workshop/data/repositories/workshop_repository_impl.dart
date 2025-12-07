import '../../domain/entities/workshop_entity.dart';
import '../../domain/repositories/workshop_repository.dart';
import '../datasources/workshop_remote_datasource.dart';

class WorkshopRepositoryImpl implements WorkshopRepository {
  final WorkshopRemoteDataSource remote;

  WorkshopRepositoryImpl(this.remote);

  @override
  Future<bool> registerWorkshop({
    required String mechanicUuid,
    required String workshopName,
    required double latitude,
    required double longitude,
  }) {
    return remote.registerWorkshop(
      mechanicUuid: mechanicUuid,
      workshopName: workshopName,
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  Future<List<WorkshopEntity>> getAllWorkshops() {
    return remote.getAllWorkshops();
  }

  @override
  Future<WorkshopEntity> getWorkshopById(String mechanicUuid) {
    return remote.getWorkshopById(mechanicUuid);
  }
}
