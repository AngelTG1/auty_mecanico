import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/http/api_constants.dart';

class EvaluateRemoteDatasource {
  Future<List<dynamic>> getRandomQuestions() async {
    final url = Uri.parse('${ApiConstants.questions}/randoms');

    final res = await http.get(url);

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Error al cargar preguntas");
    }
  }

  Future<Map<String, dynamic>> sendExam({
    required String mechanicUuid,
    required List<Map<String, dynamic>> answers,
  }) async {
    final url = Uri.parse('${ApiConstants.evaluate}/check');

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"mechanic_uuid": mechanicUuid, "answers": answers}),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Error al enviar examen");
    }
  }
}
