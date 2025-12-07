import '../../domain/entities/exam_result_entity.dart';

class ExamResultModel extends ExamResultEntity {
  ExamResultModel({
    required super.mechanicUuid,
    required super.score,
    required super.approved,
  });

  factory ExamResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return ExamResultModel(
      mechanicUuid: data['mechanic_uuid'],
      score: data['score'],
      approved: data['approved'],
    );
  }
}
