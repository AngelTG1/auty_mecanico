import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:auty_mecanico/feature/auth/data/datasources/auth_remote_datasource.dart';
import 'package:auty_mecanico/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:auty_mecanico/feature/auth/domain/entities/auth_entity.dart';
import 'package:auty_mecanico/feature/auth/domain/usecases/login_usecase.dart';
import 'package:auty_mecanico/feature/auth/domain/usecases/register_usecase.dart';

import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/core/router/app_routes.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepositoryImpl _repository =
      AuthRepositoryImpl(AuthRemoteDataSource());

  late final LoginUseCase _loginUseCase = LoginUseCase(_repository);
  late final RegisterUseCase _registerUseCase =
      RegisterUseCase(_repository);

  AuthEntity? user;
  bool isLoading = false;

  String? nameError;
  String? phoneError;
  String? emailError;
  String? passwordError;

  void clearErrors() {
    nameError = null;
    phoneError = null;
    emailError = null;
    passwordError = null;
    notifyListeners();
  }

  // ============================================================
  // ✅ LOGIN → SIEMPRE A HOME
  // ============================================================
  Future<bool> login(
    BuildContext context,
    String email,
    String password,
  ) async {
    clearErrors();
    isLoading = true;
    notifyListeners();

    try {
      final authUser = await _loginUseCase.call(email, password);
      await _saveSession(authUser);

      isLoading = false;
      notifyListeners();

      if (context.mounted) {
        context.go(AppRoutes.home); // ✅ SIEMPRE HOME
      }

      return true;
    } catch (e) {
      passwordError = e.toString().replaceAll("Exception: ", "");
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // ✅ REGISTER → SIEMPRE A HOME
  // ============================================================
  Future<bool> register({
    required BuildContext context,
    required String name,
    required String phone,
    required String email,
    required String password,
    required bool isMechanic,
  }) async {
    clearErrors();
    isLoading = true;
    notifyListeners();

    // Validaciones básicas
    if (name.isEmpty) nameError = "Nombre requerido";
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) phoneError = "Teléfono inválido";
    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$')
        .hasMatch(email.trim())) {
      emailError = "Correo inválido";
    }
    if (password.length < 8) passwordError = "Mínimo 8 caracteres";

    if (nameError != null ||
        phoneError != null ||
        emailError != null ||
        passwordError != null) {
      isLoading = false;
      notifyListeners();
      return false;
    }

    try {
      final newUser = await _registerUseCase.call(
        name: name,
        phone: phone,
        email: email,
        password: password,
        isMechanic: isMechanic,
      );

      await _saveSession(newUser);

      isLoading = false;
      notifyListeners();

      if (context.mounted) {
        context.go(AppRoutes.home); // ✅ SIEMPRE HOME
      }

      return true;
    } catch (e) {
      emailError = e.toString().replaceAll("Exception: ", "");
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // ✅ GUARDAR SESIÓN
  // ============================================================
  Future<void> _saveSession(AuthEntity userData) async {
    user = userData;

    await SecureStorageService.write("token", userData.token);
    await SecureStorageService.write("userUuid", userData.uuid);
    await SecureStorageService.write("mechanicUuid", userData.mechanicUuid);
    await SecureStorageService.write("userName", userData.name);
    await SecureStorageService.write("userPhone", userData.phone);
    await SecureStorageService.write("userEmail", userData.email);

    if (userData.profileImage != null &&
        userData.profileImage!.isNotEmpty &&
        userData.profileImage != "null") {
      await SecureStorageService.write(
          "profileImage", userData.profileImage!);
    }
  }
}
