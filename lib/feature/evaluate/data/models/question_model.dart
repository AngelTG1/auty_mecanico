import '../../domain/entities/question_entity.dart';
import 'answer_model.dart';

class QuestionModel extends QuestionEntity {
  QuestionModel({
    required super.id,
    required super.questionText,
    required super.answers,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'],
      questionText: json['questionText'],
      answers: (json['answers'] as List)
          .map((a) => AnswerModel.fromJson(a))
          .toList(),
    );
  }
}
