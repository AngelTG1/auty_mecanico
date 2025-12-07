import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';

import '../provider/workshop_provider.dart';

class WorkshopInfoPage extends StatefulWidget {
  const WorkshopInfoPage({super.key});

  @override
  State<WorkshopInfoPage> createState() => _WorkshopInfoPageState();
}

class _WorkshopInfoPageState extends State<WorkshopInfoPage> {
  String addressText = "Cargando dirección...";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<WorkshopProvider>();
      await provider.loadMyWorkshop();

      if (provider.myWorkshop != null) {
        _loadAddress(
          provider.myWorkshop!.latitude,
          provider.myWorkshop!.longitude,
        );
      }
    });
  }

  // ===============================
  // 🌍 OBTENER DIRECCIÓN REAL
  // ===============================
  Future<void> _loadAddress(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      final p = placemarks.first;

      setState(() {
        addressText =
            "${p.street ?? ''}, ${p.subLocality ?? ''}, ${p.locality ?? ''}, ${p.administrativeArea ?? ''}";
      });
    } catch (_) {
      setState(() {
        addressText = "No se pudo obtener la dirección";
      });
    }
  }

  // ===============================
  // 📅 FORMATEAR FECHA: YYYY-MM-DD
  // ===============================
  String _formatDate(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    } catch (_) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkshopProvider>();
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: SafeArea(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.myWorkshop == null
            ? const Center(
                child: Text(
                  "No tienes taller registrado",
                  style: TextStyle(fontSize: 16),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ===============================
                    // 🔵 HEADER TIPO UBER
                    // ===============================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF235FE8), Color(0xFF1A4BD8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 14,
                            color: Colors.black.withOpacity(0.12),
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.store_mall_directory,
                            size: 42,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            provider.myWorkshop!.workshopName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 18,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  addressText,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ===============================
                    // 📄 INFO DEL TALLER
                    // ===============================
                    _infoCard(
                      title: "Información del Taller",
                      items: [
                        _item(
                          "Fecha de registro",
                          _formatDate(provider.myWorkshop!.timestamp),
                        ),
                        _item(
                          "Certificado",
                          provider.myWorkshop!.certificateNumber ?? "N/A",
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ===============================
                    // 👤 PROPIETARIO
                    // ===============================
                    _infoCard(
                      title: "Datos del Propietario",
                      items: [
                        _item("Nombre", provider.myWorkshop!.userName ?? ""),
                        _item("Teléfono", provider.myWorkshop!.userPhone ?? ""),
                        _item("Correo", provider.myWorkshop!.userEmail ?? ""),
                      ],
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),

      // ===============================
      // 🏠 BOTÓN HOME FLOTANTE (UBER STYLE)
      // ===============================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF235FE8),
        elevation: 6,
        onPressed: () {
          Navigator.pop(context);
        },
        child: const Icon(Icons.home, color: Colors.white),
      ),
    );
  }

  // ===============================
  // 🧩 TARJETA PROFESIONAL
  // ===============================
  Widget _infoCard({required String title, required List<Widget> items}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: Colors.black.withOpacity(0.06),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 24),
          ...items,
        ],
      ),
    );
  }

  // ===============================
  // 📌 ITEM PROFESIONAL
  // ===============================
  Widget _item(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
