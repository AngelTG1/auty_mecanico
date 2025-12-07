import '../repositories/mechanic_comment_repository.dart';

class GetMechanicStatsUseCase {
  final MechanicCommentRepository repo;

  GetMechanicStatsUseCase(this.repo);

  Future<Map<String, dynamic>> call(String mechanicUuid) {
    return repo.getMechanicStats(mechanicUuid);
  }
}
