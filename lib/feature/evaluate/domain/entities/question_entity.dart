import 'answer_entity.dart';

class QuestionEntity {
  final String id;
  final String questionText;
  final List<AnswerEntity> answers;

  QuestionEntity({
    required this.id,
    required this.questionText,
    required this.answers,
  });
}
