import '../repositories/mechanic_comment_repository.dart';

class GetRehireProbabilityUseCase {
  final MechanicCommentRepository repo;

  GetRehireProbabilityUseCase(this.repo);

  Future<Map<String, dynamic>> call(String mechanicUuid) {
    return repo.getRehireProbability(mechanicUuid);
  }
}
