import 'package:dio/dio.dart';
import '../http/api_constants.dart';
import './secure_storage_service.dart';

class EvaluateGuardService {
  static final Dio _dio = Dio();

  static Future<bool> hasApprovedExam() async {
    try {
      final mechanicUuid = await SecureStorageService.read("mechanicUuid");

      if (mechanicUuid == null) return false;

      final res = await _dio.get(
        "${ApiConstants.evaluate}/exam-result/$mechanicUuid",
      );

      return res.data["score"] == 100;
    } catch (_) {
      return false;
    }
  }
}
