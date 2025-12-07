import '../entities/question_entity.dart';
import '../entities/exam_result_entity.dart';

abstract class EvaluateRepository {
  Future<List<QuestionEntity>> getRandomQuestions();

  Future<ExamResultEntity> sendExam(
    String mechanicUuid,
    List<Map<String, dynamic>> answers,
  );
}
