import 'package:flutter/material.dart';
import '../../domain/entities/question_entity.dart';
import '../../domain/entities/exam_result_entity.dart';
import '../../domain/usecases/get_random_questions_usecase.dart';
import '../../domain/usecases/send_exam_usecase.dart';
import 'package:auty_mecanico/core/services/secure_storage_service.dart';

class EvaluateProvider extends ChangeNotifier {
  final GetRandomQuestionsUseCase getQuestions;
  final SendExamUseCase sendExamUseCase;

  EvaluateProvider(this.getQuestions, this.sendExamUseCase);

  List<QuestionEntity> questions = [];
  Map<String, String> selectedAnswers = {};
  bool loading = false;
  ExamResultEntity? result;

  // ===============================
  // ✅ CARGAR PREGUNTAS
  // ===============================
  Future<void> loadQuestions() async {
    loading = true;
    result = null;
    selectedAnswers.clear();
    notifyListeners();

    try {
      questions = await getQuestions();
    } catch (e) {
      questions = [];
    }

    loading = false;
    notifyListeners();
  }

  // ===============================
  // ✅ SELECCIONAR / DESMARCAR RESPUESTA (TOGGLE REAL)
  // ===============================
  void selectAnswer(String questionId, String answerId) {
    final current = selectedAnswers[questionId];

    if (current == answerId) {
      // 🔁 Si vuelve a tocar la misma → se desmarca
      selectedAnswers.remove(questionId);
    } else {
      // ✅ Si toca otra → se selecciona
      selectedAnswers[questionId] = answerId;
    }

    notifyListeners();
  }

  // ===============================
  // ✅ ENVIAR EXAMEN
  // ===============================
  Future<void> submitExam() async {
    final mechanicUuid = await SecureStorageService.read("mechanicUuid");

    if (mechanicUuid == null || mechanicUuid.isEmpty) return;

    final answers = selectedAnswers.entries.map((e) {
      return {"questionId": e.key, "selectedAnswerId": e.value};
    }).toList();

    loading = true;
    notifyListeners();

    try {
      result = await sendExamUseCase(mechanicUuid, answers);
    } catch (_) {
      result = null;
    }

    loading = false;
    notifyListeners();
  }
}
