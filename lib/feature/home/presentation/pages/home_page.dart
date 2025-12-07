import 'package:auty_mecanico/core/services/evaluate_guard_service.dart';
import 'package:auty_mecanico/core/widgets/internet_aware_wrapper.dart';
import 'package:auty_mecanico/feature/comments/presentation/pages/mechanic_evolution_page.dart';
import 'package:auty_mecanico/feature/home/presentation/widget/incoming_request_dialog.dart';
import 'package:auty_mecanico/feature/workshop/presentation/provider/workshop_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:auty_mecanico/core/services/secure_storage_service.dart';
import 'package:auty_mecanico/core/router/app_routes.dart';
import 'package:auty_mecanico/core/ws/ws_service.dart';

import '../widget/home_header_widget.dart';
import '../widget/option_card_widget.dart';
import '../widget/history_empty.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool loading = true;
  String? userName;
  String? userEmail;
  String? mechanicUuid;
  String? profileImage;

  bool wsListenerAdded = false;

  @override
  void initState() {
    super.initState();
    _loadData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ws = context.read<WsService>();

      if (!wsListenerAdded) {
        wsListenerAdded = true;

        ws.addListener(() {
          final msg = ws.incomingRequest;
          if (msg != null) {
            _showIncomingRequest(msg["data"]);
            ws.clearIncoming();
          }
        });
      }
    });
  }

  // ===============================
  // CARGAR DATOS DEL PERFIL + WS
  // ===============================
  Future<void> _loadData() async {
    userName = await SecureStorageService.read('userName');
    userEmail = await SecureStorageService.read('userEmail');
    mechanicUuid = await SecureStorageService.read('mechanicUuid');
    profileImage = await SecureStorageService.read('profileImage');

    if (mounted) {
      await context.read<WorkshopProvider>().checkWorkshopExists();
    }

    setState(() => loading = false);

    final ws = context.read<WsService>();

    if (mechanicUuid != null && !ws.connected) {
      ws.connectAsMechanic(mechanicUuid!);
    }
  }

  // ===============================
  // MOSTRAR MODAL DE SOLICITUD
  // ===============================
  void _showIncomingRequest(Map<String, dynamic> data) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return IncomingRequestDialog(
          data: data,
          onAccept: () {
            Navigator.pop(context);
            context.read<WsService>().acceptRequest(
              data["uuid"],
              mechanicUuid!,
              data["driverUuid"],
            );

            context.push(AppRoutes.mechanicNavigation, extra: data);
          },
          onReject: () {
            Navigator.pop(context);
            context.read<WsService>().rejectRequest(
              data["uuid"],
              mechanicUuid!,
              data["driverUuid"],
            );
          },
        );
      },
    );
  }

  // ===============================
  // UI
  // ===============================
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final workshopProvider = context.watch<WorkshopProvider>();

    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return InternetAwareWrapper(
      child: Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadData,
            color: const Color(0xFF1E329D),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeaderWidget(
                    userName: userName ?? "",
                    userEmail: userEmail ?? "",
                    profileImage: profileImage,
                    onLogoutTap: () async {
                      await SecureStorageService.clear();
                      context.go(AppRoutes.login);
                    },
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Vuelve a poner en el camino a los conductores",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  // ===============================
                  // OPCIONES
                  // ===============================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OptionCardWidget(
                        icon: Icons.workspace_premium_rounded,
                        label: "Info. Taller",
                        onTap: workshopProvider.hasWorkshop
                            ? () => context.push(AppRoutes.workshopInfo)
                            : () {},

                        width: width * 0.44,
                      ),

                      OptionCardWidget(
                        icon: Icons.history,
                        label: "Evolución",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MechanicEvolutionPage(),
                            ),
                          );
                        },
                        width: width * 0.44,
                      ),
                    ],
                  ),

                  // ===============================
                  // BOTÓN REGISTRAR TALLER
                  // ===============================
                  if (!workshopProvider.hasWorkshop)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final hasApproved =
                                await EvaluateGuardService.hasApprovedExam();

                            if (!hasApproved && context.mounted) {
                              // 👉 NO ha aprobado → lo mandas al EXAMEN
                              context.go(AppRoutes.evaluate);
                            } else {
                              // ✅ YA tiene 100 → directo a CREAR TALLER
                              context.go(AppRoutes.workshopRegister);
                            }
                          },
                          icon: const Icon(
                            Icons.assignment,
                            color: Color(0xFFFFFFFF),
                          ),
                          label: const Text(
                            "Registrar Taller",
                            style: TextStyle(color: Color(0xFFFFFFFF)),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            backgroundColor: const Color(0xFF235FE8),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 25),

                  const Text(
                    "Historial de Servicios",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const HistoryEmpty(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
