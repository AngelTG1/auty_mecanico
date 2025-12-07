import '../repositories/mechanic_comment_repository.dart';

class GetMechanicEvolutionUseCase {
  final MechanicCommentRepository repo;

  GetMechanicEvolutionUseCase(this.repo);

  Future<List<dynamic>> call(String mechanicUuid) {
    return repo.getEvolution(mechanicUuid);
  }
}
