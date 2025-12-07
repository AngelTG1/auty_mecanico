import 'package:flutter/material.dart';

// 👉 IMPORTA LAS PÁGINAS
import 'home_page.dart';
import 'stats_page.dart';
import 'package:auty_mecanico/feature/profile/presentation/pages/profile_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // 👉 3 PANTALLAS: INICIO – ESTADÍSTICA – PERFIL
  final List<Widget> _pages = const [HomePage(), StatsPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF7F5F6),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: Colors.transparent,

          selectedItemColor: Color(0xFF1E329D),
          unselectedItemColor: Colors.grey,

          onTap: (index) {
            setState(() => _currentIndex = index);
          },

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: "Inicio",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: "Estadística",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: "Perfil",
            ),
          ],
        ),
      ),
    );
  }
}
