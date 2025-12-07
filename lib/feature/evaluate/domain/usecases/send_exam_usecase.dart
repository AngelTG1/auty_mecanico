import '../repositories/evaluate_repository.dart';

class SendExamUseCase {
  final EvaluateRepository repository;

  SendExamUseCase(this.repository);

  Future call(String mechanicUuid, List<Map<String, dynamic>> answers) {
    return repository.sendExam(mechanicUuid, answers);
  }
}
