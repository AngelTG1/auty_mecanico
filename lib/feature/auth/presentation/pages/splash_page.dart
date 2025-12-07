import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/core/router/app_routes.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final token = await SecureStorageService.read("token");
    final uuid = await SecureStorageService.read("userUuid");

    // 🔥 Si tiene sesión → directo al home
    if (token != null && token.isNotEmpty && uuid != null && uuid.isNotEmpty) {
      if (!mounted) return;
      context.go(AppRoutes.home);
      return;
    }

    // ❗ Si NO tiene sesión → login
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
