abstract class MechanicCommentRepository {
  Future<Map<String, dynamic>> getMechanicStats(String mechanicUuid);
  Future<Map<String, dynamic>> getRehireProbability(String mechanicUuid);
  Future<List<dynamic>> getMechanicComments(String mechanicUuid);
  Future<List<dynamic>> getEvolution(String mechanicUuid);
}
