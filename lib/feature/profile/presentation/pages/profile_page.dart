import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/core/router/app_routes.dart';
import 'package:auty_mecanico/feature/profile/presentation/pages/data_perfil_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool loading = true;
  String? userName;
  String? userEmail;
  String? profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final name = await SecureStorageService.read('userName');
    final email = await SecureStorageService.read('userEmail');
    final img = await SecureStorageService.read('profileImage');

    if (!mounted) return;

    setState(() {
      userName = name ?? 'Mecánico';
      userEmail = email ?? 'Correo no disponible';
      profileImageUrl = img;
      loading = false;
    });
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '¿Cerrar sesión?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            '¿Estás seguro de que deseas cerrar sesión?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF235EE8),
                foregroundColor: Colors.white,
              ),
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await SecureStorageService.clear();
      if (!mounted) return;
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final double titleFont = width * 0.045;
    final double avatarRadius = width * 0.060;
    final double avatarIcon = width * 0.056;
    final double nameFont = width * 0.035;
    final double emailFont = width * 0.028;
    final double cardPadding = width * 0.045;
    final double spacing = width * 0.035;
    final double optionIcon = width * 0.065;
    final double optionFont = width * 0.04;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(width * 0.04),
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Configuración de perfil",
                      style: TextStyle(
                        fontSize: titleFont,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: spacing * 1.5),

                    // FOTO + nombre + correo
                    Container(
                      padding: EdgeInsets.all(cardPadding),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: avatarRadius,
                            backgroundColor: const Color(0xFF235EE8),
                            backgroundImage:
                                (profileImageUrl != null &&
                                        profileImageUrl!.isNotEmpty)
                                    ? NetworkImage(profileImageUrl!)
                                    : null,
                            child: (profileImageUrl == null ||
                                    profileImageUrl!.isEmpty)
                                ? Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: avatarIcon,
                                  )
                                : null,
                          ),
                          SizedBox(width: spacing),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName ?? '',
                                  style: TextStyle(
                                    fontSize: nameFont,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  userEmail ?? '',
                                  style: TextStyle(
                                    fontSize: emailFont,
                                    color: Colors.black54,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // BOTÓN CERRAR SESIÓN
                    GestureDetector(
                      onTap: _confirmLogout,
                      child: Container(
                        padding: EdgeInsets.all(cardPadding),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: const Color(0xFFE0E0E0),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Cerrar sesión",
                              style: TextStyle(
                                fontSize: optionFont,
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: spacing),
                            Icon(
                              Icons.logout_rounded,
                              color: Colors.blue,
                              size: optionIcon * 0.8,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: spacing * 2),

                    // OPCIONES
                    _buildOptionCard(
                      icon: Icons.person_outline_rounded,
                      text: "Perfil",
                      iconColor: Colors.black87,
                      iconSize: optionIcon,
                      textFont: optionFont,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DataPerfilPage(),
                          ),
                        );
                        _loadProfile(); // refrescar al volver
                      },
                    ),
                    SizedBox(height: spacing),

                    _buildOptionCard(
                      icon: Icons.lock_outline,
                      text: "Seguridad de la cuenta",
                      iconColor: Colors.black87,
                      iconSize: optionIcon,
                      textFont: optionFont,
                      onTap: () {
                        // aquí luego metes tu pantalla de seguridad
                      },
                    ),
                    SizedBox(height: spacing),

                    // _buildOptionCard(
                    //   icon: Icons.privacy_tip_outlined,
                    //   text: "Política de privacidad",
                    //   iconColor: Colors.black87,
                    //   iconSize: optionIcon,
                    //   textFont: optionFont,
                    //   onTap: () {
                    //     context.push(AppRoutes.privacyWeb);
                    //   },
                    // ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String text,
    required Color iconColor,
    required double iconSize,
    required double textFont,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(iconSize * 0.6),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: iconSize, color: iconColor),
                SizedBox(width: iconSize * 0.5),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: textFont,
                    fontWeight: FontWeight.w600,
                    color: iconColor,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: iconSize * 0.55,
              color: Colors.black87,
            ),
          ],
        ),
      ),
    );
  }
}
