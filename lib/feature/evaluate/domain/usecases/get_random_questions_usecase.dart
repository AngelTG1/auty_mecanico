import '../repositories/evaluate_repository.dart';

class GetRandomQuestionsUseCase {
  final EvaluateRepository repository;

  GetRandomQuestionsUseCase(this.repository);

  Future call() => repository.getRandomQuestions();
}
