import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:auty_mecanico/core/http/api_constants.dart';
import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/core/services/evaluate_guard_service.dart';

import '../../domain/usecases/workshop_register_usecase.dart';
import '../../data/repositories/workshop_repository_impl.dart';
import '../../data/datasources/workshop_remote_datasource.dart';
import '../../domain/entities/workshop_entity.dart';

class WorkshopProvider extends ChangeNotifier {
  final Dio _dio = Dio();
  final WorkshopRegisterUseCase _registerUseCase = WorkshopRegisterUseCase(
    WorkshopRepositoryImpl(WorkshopRemoteDataSource()),
  );

  bool isLoading = false;
  bool hasWorkshop = false;
  bool canRegister = false; // ✅ NUEVO
  String? error;

  WorkshopEntity? myWorkshop;

  // ==========================================
  // 🔍 Verificar si ya tiene taller
  // ==========================================
  Future<bool> checkWorkshopExists() async {
    final mechanicUuid = await SecureStorageService.read("mechanicUuid");

    if (mechanicUuid == null || mechanicUuid.isEmpty) {
      hasWorkshop = false;
      notifyListeners();
      return false;
    }

    try {
      final res = await _dio.get(
        "${ApiConstants.location}/workshops/$mechanicUuid",
      );

      hasWorkshop = res.statusCode == 200 && res.data != null;
    } catch (_) {
      hasWorkshop = false;
    }

    notifyListeners();
    return hasWorkshop;
  }

  // ==========================================
  // ✅ VALIDAR EXAMEN
  // ==========================================
  Future<void> checkExamPermission() async {
    isLoading = true;
    notifyListeners();

    canRegister = await EvaluateGuardService.hasApprovedExam();

    isLoading = false;
    notifyListeners();
  }

  // ==========================================
  // 🏭 Registrar taller
  // ==========================================
  Future<bool> registerWorkshop({
    required String workshopName,
    required double latitude,
    required double longitude,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final mechanicUuid = await SecureStorageService.read("mechanicUuid");

    try {
      final ok = await _registerUseCase.call(
        mechanicUuid: mechanicUuid!,
        workshopName: workshopName,
        latitude: latitude,
        longitude: longitude,
      );

      hasWorkshop = true;
      isLoading = false;
      notifyListeners();
      return ok;
    } catch (e) {
      error = e.toString().replaceAll("Exception: ", "");
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ==========================================
  // ✅ Cargar MI Taller
  // ==========================================
  Future<void> loadMyWorkshop() async {
    isLoading = true;
    notifyListeners();

    final mechanicUuid = await SecureStorageService.read("mechanicUuid");

    if (mechanicUuid == null || mechanicUuid.isEmpty) {
      isLoading = false;
      myWorkshop = null;
      notifyListeners();
      return;
    }

    try {
      final res = await _dio.get(
        "${ApiConstants.location}/workshops/$mechanicUuid",
      );

      myWorkshop = WorkshopEntity(
        mechanicUuid: res.data["mechanicUuid"],
        workshopName: res.data["workshopName"],
        latitude: (res.data["lat"]).toDouble(),
        longitude: (res.data["lng"]).toDouble(),
        timestamp: res.data["timestamp"],
        certificateNumber: res.data["mechanic"]?["certificateNumber"],
        userName: res.data["user"]?["name"]?["value"],
        userPhone: res.data["user"]?["phone"]?["value"],
        userEmail: res.data["user"]?["email"]?["value"],
      );
    } catch (_) {
      myWorkshop = null;
    }

    isLoading = false;
    notifyListeners();
  }
}
