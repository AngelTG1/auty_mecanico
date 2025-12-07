import '../../domain/repositories/mechanic_comment_repository.dart';
import '../datasources/mechanic_comment_remote_ds.dart';

class MechanicCommentRepositoryImpl implements MechanicCommentRepository {
  final MechanicCommentRemoteDS remote;

  MechanicCommentRepositoryImpl(this.remote);

  @override
  Future<Map<String, dynamic>> getMechanicStats(String mechanicUuid) {
    return remote.getMechanicStats(mechanicUuid);
  }

  @override
  Future<Map<String, dynamic>> getRehireProbability(String mechanicUuid) {
    return remote.getRehireProbability(mechanicUuid);
  }

  @override
  Future<List<dynamic>> getMechanicComments(String mechanicUuid) {
    return remote.getMechanicComments(mechanicUuid);
  }

  @override
  Future<List<dynamic>> getEvolution(String mechanicUuid) {
    return remote.getEvolution(mechanicUuid);
  }
}
