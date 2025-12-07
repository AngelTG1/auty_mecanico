import 'package:flutter/material.dart';
import '../../domain/entities/question_entity.dart';
import 'answer_tile.dart';

class QuestionCard extends StatelessWidget {
  final QuestionEntity question;
  final String? selectedAnswer;
  final Function(String) onSelect;

  const QuestionCard({
    super.key,
    required this.question,
    required this.selectedAnswer,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final letters = ['a', 'b', 'c', 'd'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🟣 TARJETA DE PREGUNTA
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: const Color(0xFFF3DFFD),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            question.questionText,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        // ✅ RESPUESTAS CON TOGGLE
        ...List.generate(question.answers.length, (index) {
          final answer = question.answers[index];

          return AnswerTile(
            text: answer.text,
            letter: letters[index],
            isSelected: selectedAnswer == answer.id,
            onTap: () {
              // ✅ AQUI SE ACTIVA / DESACTIVA
              onSelect(answer.id);
            },
          );
        }),
      ],
    );
  }
}
