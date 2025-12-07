import 'dart:io';

import 'package:auty_mecanico/feature/profile/data/upload_profile_image_mec.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:auty_mecanico/core/services/secure_storage_service.dart';


class DataPerfilPage extends StatefulWidget {
  const DataPerfilPage({super.key});

  @override
  State<DataPerfilPage> createState() => _DataPerfilPageState();
}

class _DataPerfilPageState extends State<DataPerfilPage> {
  String? userName;
  String? userEmail;
  String? userPhone;
  String? certificateNumber; // número de cédula / certificado del mecánico
  String? profileImage;
  bool loading = true;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final name = await SecureStorageService.read('userName');
    final email = await SecureStorageService.read('userEmail');
    final phone = await SecureStorageService.read('userPhone');
    final cert = await SecureStorageService.read('certificateNumber');
    final img = await SecureStorageService.read('profileImage');

    if (!mounted) return;

    setState(() {
      userName = name ?? 'No disponible';
      userEmail = email ?? 'No disponible';
      userPhone = (phone == null || phone.isEmpty) ? 'Sin verificar' : phone;
      certificateNumber = cert ?? 'No disponible';
      profileImage = img;
      loading = false;
    });
  }

  // 🔵 Elegir imagen de la galería
  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {
      await _uploadImage(File(picked.path));
    }
  }

  // 🚀 Subir imagen usando nuestro uploader
  Future<void> _uploadImage(File file) async {
    final uuid = await SecureStorageService.read('userUuid');
    if (uuid == null) return;

    try {
      final newUrl = await MechanicProfileImageUploader.uploadProfileImage(
        userUuid: uuid,
        imageFile: file,
      );

      if (!mounted) return;

      setState(() {
        profileImage = newUrl;
      });

      // Si quieres cerrar y refrescar la pantalla anterior:
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al subir imagen: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final double titleFont = width * 0.045;
    final double tileLabelFont = width * 0.032;
    final double tileValueFont = width * 0.038;
    final double iconSize = width * 0.065;
    final double tilePadding = width * 0.04;
    final double spacing = width * 0.06;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.3,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          "Datos del perfil",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: titleFont,
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // FOTO DE PERFIL
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: width * 0.18,
                          backgroundColor: Colors.grey[300],
                          backgroundImage:
                              (profileImage != null && profileImage!.isNotEmpty)
                              ? NetworkImage(profileImage!)
                              : null,
                          child: (profileImage == null || profileImage!.isEmpty)
                              ? Icon(
                                  Icons.person,
                                  size: width * 0.15,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        SizedBox(height: spacing * 0.6),

                        // 🔵 Botón editar foto
                        GestureDetector(
                          onTap: _pickImage,
                          child: Text(
                            "Editar foto",
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: tileLabelFont,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: spacing * 1.2),

                  // TILES DE INFO
                  _buildInfoTile(
                    icon: Icons.person_outline,
                    label: "Nombre completo",
                    value: userName,
                    iconSize: iconSize,
                    labelFont: tileLabelFont,
                    valueFont: tileValueFont,
                    padding: tilePadding,
                  ),
                  SizedBox(height: spacing),

                  _buildInfoTile(
                    icon: Icons.email_outlined,
                    label: "Correo electrónico",
                    value: userEmail,
                    iconSize: iconSize,
                    labelFont: tileLabelFont,
                    valueFont: tileValueFont,
                    padding: tilePadding,
                  ),
                  SizedBox(height: spacing),

                  _buildInfoTile(
                    icon: Icons.phone_outlined,
                    label: "Teléfono",
                    value: userPhone,
                    iconSize: iconSize,
                    labelFont: tileLabelFont,
                    valueFont: tileValueFont,
                    padding: tilePadding,
                  ),
                  SizedBox(height: spacing),

                  _buildInfoTile(
                    icon: Icons.build_outlined,
                    label: "Número de certificado",
                    value: certificateNumber,
                    iconSize: iconSize,
                    labelFont: tileLabelFont,
                    valueFont: tileValueFont,
                    padding: tilePadding,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String? value,
    required double iconSize,
    required double labelFont,
    required double valueFont,
    required double padding,
  }) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF235EE8), size: iconSize),
          SizedBox(width: padding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: labelFont,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? 'No disponible',
                  style: TextStyle(
                    fontSize: valueFont,
                    fontWeight: FontWeight.w600,
                    color: value == 'Sin verificar'
                        ? Colors.redAccent
                        : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
