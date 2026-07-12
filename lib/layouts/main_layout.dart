import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/topbar.dart';
import '../widgets/bottom_nav.dart';

final _pageTitles = {
  '/dashboard': 'Dashboard',
  '/finance': 'Keuangan',
  '/products': 'Produk',
  '/jobs': 'Lowongan',
  '/profile': 'Profil',
};

class MainLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const MainLayout({super.key, required this.navigationShell});

  String _getTitle(String location) {
    final base = '/${location.split('/')[1]}';
    return _pageTitles[base] ?? 'PIRLO_APP';
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    return Scaffold(
      body: Column(
        children: [
          Topbar(title: _getTitle(location)),
          Expanded(child: navigationShell),
          AppBottomNav(
            currentIndex: navigationShell.currentIndex,
            onTap: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
          ),
        ],
      ),
    );
  }
}
