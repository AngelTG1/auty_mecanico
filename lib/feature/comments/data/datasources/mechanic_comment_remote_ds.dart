import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/http/api_constants.dart';

class MechanicCommentRemoteDS {
  final String baseUrl = ApiConstants.comments;

  /// 📌 Obtener estadísticas completas del mecánico
  Future<Map<String, dynamic>> getMechanicStats(String mechanicUuid) async {
    final url = Uri.parse("$baseUrl/mecanico/resumen/$mechanicUuid");
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Error al obtener estadísticas del mecánico");
    }

    return jsonDecode(response.body);
  }

  /// 📌 Obtener comentarios del mecánico (CON TOXICIDAD)
  Future<List<dynamic>> getMechanicComments(String mechanicUuid) async {
    final url = Uri.parse("$baseUrl/comentarios/mecanico/$mechanicUuid");

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Error al obtener comentarios");
    }

    return jsonDecode(response.body)["comentarios"];
  }

  /// 🧠 Probabilidad de recontratación
  Future<Map<String, dynamic>> getRehireProbability(String mechanicUuid) async {
    final url = Uri.parse("$baseUrl/probabilidad-recontratacion/$mechanicUuid");

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Error al obtener probabilidad");
    }

    return jsonDecode(response.body);
  }

  /// 📈 Evolución histórica del mecánico (clustering)
  Future<List<dynamic>> getEvolution(String mechanicUuid) async {
    final url = Uri.parse("$baseUrl/evolucion/$mechanicUuid");

    final response = await http.get(url);

    if (response.statusCode != 200) {
      print("ERROR EN EVOLUCION: ${response.statusCode} ${response.body}");
      throw Exception("Error al obtener evolución del mecánico");
    }

    return jsonDecode(response.body)["historial"];
  }
}
