import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/feature/workshop/presentation/provider/workshop_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:auty_mecanico/core/router/app_routes.dart';
import 'package:provider/provider.dart';

// ⭐ IMPORTANTE
import 'package:auty_mecanico/core/widgets/internet_aware_wrapper.dart';

class WorkshopRegisterPage extends StatefulWidget {
  const WorkshopRegisterPage({super.key});

  @override
  State<WorkshopRegisterPage> createState() => _WorkshopRegisterPageState();
}

class _WorkshopRegisterPageState extends State<WorkshopRegisterPage> {
  final ownerCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final locationCtrl = TextEditingController();

  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    _loadOwner();
  }

  Future<void> _loadOwner() async {
    ownerCtrl.text = await SecureStorageService.read("userName") ?? "";
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return InternetAwareWrapper(
      // ⭐ AQUI SE AGREGA EL WRAPPER
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Stack(
              children: [
                _header(),
                Positioned(
                  top: 165,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _form(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(color: Color(0xFF1E329D)),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Registro del taller",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Asegúrate de que el nombre sea fácil de recordar y la ubicación sea precisa.",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.car_repair,
              color: Color(0xFF1E329D),
              size: 42,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- FORM ----------------
  Widget _form(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topRight: Radius.circular(80)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label("Dueño"),
            _input(
              controller: ownerCtrl,
              icon: Icons.person_outline,
              enabled: false,
            ),

            const SizedBox(height: 25),

            _label("Nombre del Taller"),
            _input(
              controller: nameCtrl,
              icon: Icons.car_repair,
              hint: "Nombre del taller",
            ),

            const SizedBox(height: 25),

            _label("Ubicación del Taller"),
            GestureDetector(
              onTap: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Primero escribe el nombre del taller"),
                    ),
                  );
                  return;
                }

                final result = await context.push(
                  AppRoutes.workshopMap,
                  extra: {"name": nameCtrl.text.trim()},
                );

                if (result is Map) {
                  locationCtrl.text = result["address"];
                  _lat = result["lat"];
                  _lng = result["lng"];
                  setState(() {});
                }
              },
              child: AbsorbPointer(
                child: _input(
                  controller: locationCtrl,
                  icon: Icons.location_on_outlined,
                  hint: "Selecciona ubicación",
                ),
              ),
            ),

            const SizedBox(height: 40),

            _buttonRegister(context),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ---------------- BOTÓN REGISTRAR ----------------
  Widget _buttonRegister(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          if (nameCtrl.text.isEmpty ||
              locationCtrl.text.isEmpty ||
              _lat == null ||
              _lng == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Completa todos los campos.")),
            );
            return;
          }

          final provider = context.read<WorkshopProvider>();

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );

          final ok = await provider.registerWorkshop(
            workshopName: nameCtrl.text.trim(),
            latitude: _lat!,
            longitude: _lng!,
          );

          Navigator.pop(context); // cerrar loading

          if (ok) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Taller registrado con éxito")),
            );
            context.go(AppRoutes.home);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(provider.error ?? "Error al registrar")),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3F5BF6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          "Registrar",
          style: TextStyle(fontSize: 17, color: Colors.white),
        ),
      ),
    );
  }

  // ------------- UI HELPERS -------------
  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.black87,
    ),
  );

  Widget _input({
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    bool enabled = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      child: TextField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey[600]),
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 12,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.2),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF3F5BF6), width: 1.6),
          ),
        ),
      ),
    );
  }
}
