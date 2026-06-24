import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_routes.dart';

class AdminShell extends StatelessWidget {
  final Widget child;
  final String location;

  const AdminShell({super.key, required this.child, required this.location});

  static const _destinations = [
    _NavDest(Icons.dashboard_outlined,  Icons.dashboard,    'Dashboard', AppRoutes.adminDashboard),
    _NavDest(Icons.movie_outlined,      Icons.movie,        'Películas', AppRoutes.adminMovies),
    _NavDest(Icons.people_outlined,     Icons.people,       'Usuarios',  AppRoutes.adminUsers),
    _NavDest(Icons.star_outline,        Icons.star,         'Calific.',  AppRoutes.adminRatings),
    _NavDest(Icons.local_offer_outlined,Icons.local_offer,  'Géneros',   AppRoutes.adminGenres),
  ];

  int get _selectedIndex {
    for (int i = 0; i < _destinations.length; i++) {
      if (location.startsWith(_destinations[i].route)) return i;
    }
    return 0;
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('¿Cerrar sesión?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Volverás a la pantalla de inicio de sesión.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              context.go(AppRoutes.login);
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border:
              Border(top: BorderSide(color: AppColors.divider, width: 1)),
        ),
        child: Row(
          children: [
            // Tabs de navegación
            Expanded(
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: (i) => context.go(_destinations[i].route),
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppColors.surface,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: AppColors.textTertiary,
                selectedFontSize: 10,
                unselectedFontSize: 10,
                elevation: 0,
                items: _destinations
                    .map((d) => BottomNavigationBarItem(
                          icon: Icon(d.icon, size: 22),
                          activeIcon: Icon(d.selectedIcon, size: 22),
                          label: d.label,
                        ))
                    .toList(),
              ),
            ),

            // Separador + botón de cerrar sesión
            Container(
              width: 1,
              height: kBottomNavigationBarHeight * 0.6,
              color: AppColors.divider,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(Icons.logout_rounded,
                        color: AppColors.textTertiary, size: 22),
                    tooltip: 'Cerrar sesión',
                    splashRadius: 22,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    constraints: const BoxConstraints(),
                  ),
                  const Text('Salir',
                      style: TextStyle(
                          color: AppColors.textTertiary, fontSize: 10)),
                  const SizedBox(height: 6),
                ],
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

class _NavDest {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
  const _NavDest(this.icon, this.selectedIcon, this.label, this.route);
}
