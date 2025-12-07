import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/evaluate_provider.dart';
import '../widgets/question_card.dart';
import '../widgets/submit_exam_button.dart';
import 'exam_result_page.dart';

class EvaluatePage extends StatefulWidget {
  const EvaluatePage({super.key});

  @override
  State<EvaluatePage> createState() => _EvaluatePageState();
}

class _EvaluatePageState extends State<EvaluatePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<EvaluateProvider>().loadQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EvaluateProvider>();
    final total = provider.questions.length;
    final answered = provider.selectedAnswers.length;

    return Scaffold(
      backgroundColor: Colors.white,

      // 🔙 HEADER LIMPIO SIN TIEMPO
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Row(
          children: [
            const Text("Question", style: TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              "${answered + 0}/$total",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7A3EFF),
              ),
            ),
          ],
        ),
      ),

      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔵 BARRA DE PROGRESO
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : answered / total,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation(
                      Color(0xFF2D1CCB),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // 🧠 CONTENIDO
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.questions.length,
                    itemBuilder: (_, index) {
                      final question = provider.questions[index];

                      return QuestionCard(
                        question: question,
                        selectedAnswer:
                            provider.selectedAnswers[question.id],
                        onSelect: (answerId) {
                          provider.selectAnswer(question.id, answerId);
                        },
                      );
                    },
                  ),
                ),

                // ✅ BOTÓN NEXT ABAJO
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SubmitExamButton(
                    enabled:
                        provider.selectedAnswers.length ==
                        provider.questions.length,
                    onPressed: () async {
                      await provider.submitExam();

                      if (provider.result != null && context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ExamResultPage(result: provider.result!),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
