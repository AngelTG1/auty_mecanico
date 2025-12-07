import '../../domain/repositories/evaluate_repository.dart';
import '../datasources/evaluate_remote_datasource.dart';
import '../models/question_model.dart';
import '../models/exam_result_model.dart';

class EvaluateRepositoryImpl implements EvaluateRepository {
  final EvaluateRemoteDatasource remote;

  EvaluateRepositoryImpl(this.remote);

  @override
  Future<List<QuestionModel>> getRandomQuestions() async {
    final data = await remote.getRandomQuestions();
    return data.map((q) => QuestionModel.fromJson(q)).toList();
  }

  @override
  Future<ExamResultModel> sendExam(
    String mechanicUuid,
    List<Map<String, dynamic>> answers,
  ) async {
    final data = await remote.sendExam(
      mechanicUuid: mechanicUuid,
      answers: answers,
    );

    return ExamResultModel.fromJson(data);
  }
}
