import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:auty_mecanico/core/http/api_constants.dart';
import 'package:auty_mecanico/core/services/secure_storage_service.dart';

import '../model/workshop_model.dart';

class WorkshopRemoteDataSource {
  final String baseUrl = ApiConstants.location;

  // POST /location/workshop
  Future<bool> registerWorkshop({
    required String mechanicUuid,
    required String workshopName,
    required double latitude,
    required double longitude,
  }) async {
    final token = await SecureStorageService.read("token");

    final url = Uri.parse('$baseUrl/workshop');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "mechanicUuid": mechanicUuid,
        "workshopName": workshopName,
        "latitude": latitude,
        "longitude": longitude,
      }),
    );

    if (response.statusCode == 201) {
      return true;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error["message"] ?? "Error al registrar taller");
    }
  }

  // GET /location/workshops/full
  Future<List<WorkshopModel>> getAllWorkshops() async {
    final url = Uri.parse('$baseUrl/workshops/full');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List list = jsonDecode(response.body);
      return list.map((e) => WorkshopModel.fromJson(e)).toList();
    } else {
      throw Exception('Error al obtener talleres');
    }
  }

  // GET /location/workshops/:mechanicUuid
  Future<WorkshopModel> getWorkshopById(String mechanicUuid) async {
    final url = Uri.parse('$baseUrl/workshops/$mechanicUuid');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return WorkshopModel.fromJson(data);
    } else if (response.statusCode == 404) {
      throw Exception('Taller no encontrado');
    } else {
      throw Exception('Error al obtener taller');
    }
  }
}
