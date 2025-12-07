import '../../domain/entities/answer_entity.dart';

class AnswerModel extends AnswerEntity {
  AnswerModel({required super.id, required super.text});

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      id: json['id'],
      text: json['text'],
    );
  }
}
