import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
import '../widgets/input_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool obscure1 = true;
  bool obscure2 = true;
  bool terms = false;
  bool isMechanic = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Text(
              "Regístrate",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            InputField(
              controller: nameCtrl,
              label: "Nombre",
              prefixIcon: Icons.person_outline,
              errorText: auth.nameError,
            ),

            InputField(
              controller: phoneCtrl,
              label: "Teléfono",
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_android_outlined,
              errorText: auth.phoneError,
            ),

            InputField(
              controller: emailCtrl,
              label: "Correo",
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
              errorText: auth.emailError,
            ),

            InputField(
              controller: passCtrl,
              label: "Contraseña",
              obscure: obscure1,
              prefixIcon: Icons.lock_outline,
              suffixIcon: obscure1 ? Icons.visibility : Icons.visibility_off,
              onSuffixTap: () => setState(() => obscure1 = !obscure1),
              errorText: auth.passwordError,
            ),

            InputField(
              controller: confirmCtrl,
              label: "Confirmar contraseña",
              obscure: obscure2,
              prefixIcon: Icons.lock_outline,
              suffixIcon: obscure2 ? Icons.visibility : Icons.visibility_off,
              onSuffixTap: () => setState(() => obscure2 = !obscure2),
            ),

            Row(
              children: [
                Checkbox(
                  value: terms,
                  onChanged: (v) => setState(() => terms = v ?? false),
                ),
                const Text("Acepto términos y condiciones"),
              ],
            ),

            Row(
              children: [
                Checkbox(
                  value: isMechanic,
                  onChanged: (v) => setState(() => isMechanic = v ?? false),
                ),
                const Text("Soy mecánico"),
              ],
            ),

            const SizedBox(height: 20),

            AuthButton(
              text: "Registrarme",
              loading: auth.isLoading,
              onPressed: () async {
                if (passCtrl.text != confirmCtrl.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Las contraseñas no coinciden"),
                    ),
                  );
                  return;
                }

                final ok = await auth.register(
                  context: context,
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passCtrl.text.trim(),
                  isMechanic: isMechanic,
                );

                if (ok && mounted) {
                  context.go(AppRoutes.login); 
                }
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
