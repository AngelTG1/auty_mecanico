import 'package:auty_mecanico/core/router/app_routes.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
import '../widgets/input_field.dart';

double scaleText(BuildContext context, double baseSize) {
  final width = MediaQuery.of(context).size.width;
  return baseSize * (width / 390);
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool obscure = true;
  bool acceptedTerms = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.065,
              vertical: size.height * 0.03,
            ),
            child: Column(
              children: [
                SizedBox(height: size.height * 0.08),

                Text(
                  "Auty",
                  style: TextStyle(
                    fontSize: scaleText(context, 36),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E329D),
                  ),
                ),

                SizedBox(height: size.height * 0.02),

                Text(
                  "Inicia sesión en tu cuenta",
                  style: TextStyle(
                    fontSize: scaleText(context, 20),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF393938),
                  ),
                ),

                SizedBox(height: size.height * 0.05),

                InputField(
                  controller: emailCtrl,
                  label: "Correo electrónico",
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  errorText: auth.emailError,
                ),

                InputField(
                  controller: passCtrl,
                  label: "Contraseña",
                  obscure: obscure,
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: obscure ? Icons.visibility_off : Icons.visibility,
                  onSuffixTap: () => setState(() => obscure = !obscure),
                  errorText: auth.passwordError,
                ),

                SizedBox(height: size.height * 0.03),

                AuthButton(
                  text: "Iniciar sesión",
                  loading: auth.isLoading,
                  onPressed: () async {
                    await auth.login(
                      context,
                      emailCtrl.text.trim(),
                      passCtrl.text.trim(),
                    );
                    // ❌ NO NAVEGAR AQUÍ
                  },
                ),

                SizedBox(height: size.height * 0.05),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("¿No tienes una cuenta? "),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.register),
                      child: Text(
                        "Crea una",
                        style: TextStyle(
                          color: const Color(0xFF1E329D),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: size.height * 0.05),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
