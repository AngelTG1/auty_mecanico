import 'dart:async';
import 'package:auty_mecanico/core/ws/ws_service.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class InternetAwareWrapper extends StatefulWidget {
  final Widget child;

  const InternetAwareWrapper({super.key, required this.child});

  @override
  State<InternetAwareWrapper> createState() => _InternetAwareWrapperState();
}

class _InternetAwareWrapperState extends State<InternetAwareWrapper> {
  bool showedNoInternet = false;
  StreamSubscription? _connectionSub;

  @override
  void initState() {
    super.initState();

    // Suscribirnos a cambios de conexión
    _connectionSub = Connectivity().onConnectivityChanged.listen((result) {
      
      if (!mounted) return;
      final ws = WsService.instance;

      if (result == ConnectivityResult.none) {
        // SIN INTERNET
        ws.pauseForNoInternet();

        if (!showedNoInternet) {
          showedNoInternet = true;

          _safeShowSnackBar(
            const SnackBar(
              content: Text("❌ Se perdió la conexión a internet"),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        // INTERNET RESTABLECIDO
        if (showedNoInternet) {
          showedNoInternet = false;
          ws.resumeAfterInternet();

          _safeShowSnackBar(
            const SnackBar(
              content: Text("🟢 Internet restablecido"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }

  // --- 🔥 Método seguro para mostrar SnackBar ---
  void _safeShowSnackBar(SnackBar snackBar) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return; // ⚠️ evitar crash
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    });
  }

  @override
  void dispose() {
    _connectionSub?.cancel(); // 🔥 cancelar listener al salir
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
