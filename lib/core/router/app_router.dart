import 'package:go_router/go_router.dart';
import 'package:auty_mecanico/core/router/app_routes.dart';

// ================== AUTH ==================
import 'package:auty_mecanico/feature/auth/presentation/pages/login_page.dart';
import 'package:auty_mecanico/feature/auth/presentation/pages/register_page.dart';
import 'package:auty_mecanico/feature/auth/presentation/pages/splash_page.dart';

// ================== HOME ==================
import 'package:auty_mecanico/feature/home/presentation/pages/home_page.dart';
import 'package:auty_mecanico/feature/home/presentation/pages/main_layout.dart';
import 'package:auty_mecanico/feature/home/presentation/pages/mechanic_navigation_page.dart';

// ================== WORKSHOP ==================
import 'package:auty_mecanico/feature/workshop/presentation/pages/workshop_register_page.dart';
import 'package:auty_mecanico/feature/workshop/presentation/pages/workshop_map_page.dart';
import 'package:auty_mecanico/feature/workshop/presentation/pages/workshop_info_page.dart';

// ================== EVALUATE ==================
import 'package:auty_mecanico/feature/evaluate/presentation/pages/evaluate_page.dart';

// ================== CHAT ==================
import 'package:auty_mecanico/feature/chat/presentation/pages/chat_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    // ================== AUTH ==================
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, __) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, __) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (_, __) => const RegisterPage(),
    ),

    // ================== HOME LAYOUT ==================
    GoRoute(
      path: AppRoutes.home,
      builder: (_, __) => const MainLayout(),
    ),

    // ================== WORKSHOP ==================
    GoRoute(
      path: AppRoutes.workshopRegister,
      builder: (_, __) => const WorkshopRegisterPage(),
    ),

    GoRoute(
      path: AppRoutes.workshopInfo,
      builder: (_, __) => const WorkshopInfoPage(),
    ),

    GoRoute(
      path: AppRoutes.workshopMap,
      builder: (_, state) {
        final data = state.extra as Map<String, dynamic>;
        return WorkshopMapPage(workshopName: data["name"]);
      },
    ),

    // ================== MECHANIC NAVIGATION ==================
    GoRoute(
      path: AppRoutes.mechanicNavigation,
      builder: (context, state) {
        final request = state.extra as Map<String, dynamic>;
        return MechanicNavigationPage(request: request);
      },
    ),

    // ================== CHAT ==================
    GoRoute(
      path: AppRoutes.chat,
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;

        return ChatPage(
          chatUuid: data["chatUuid"],
          driverUuid: data["driverUuid"],
          mechanicUuid: data["mechanicUuid"],
        );
      },
    ),

    // ================== EVALUATE ==================
    GoRoute(
      path: AppRoutes.evaluate,
      builder: (_, __) => const EvaluatePage(),
    ),
  ],
);
