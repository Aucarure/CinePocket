import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_routes.dart';

class UserShell extends StatelessWidget {
  final Widget child;
  final String location;
  const UserShell({super.key, required this.child, required this.location});

  static const _destinations = [
    _NavDest(Icons.home_outlined,       Icons.home,              'Inicio',          AppRoutes.userHome),
    _NavDest(Icons.explore_outlined,    Icons.explore,           'Explorar',        AppRoutes.userExplore),
    _NavDest(Icons.star_outline,        Icons.star,              'Mis Calif.',      AppRoutes.userRatings),
    _NavDest(Icons.favorite_outline,    Icons.favorite,          'Favoritos',       AppRoutes.userFavorites),
    _NavDest(Icons.person_outline,      Icons.person,            'Perfil',          AppRoutes.userProfile),
  ];

  int get _selectedIndex {
    for (int i = 0; i < _destinations.length; i++) {
      if (location.startsWith(_destinations[i].route)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider, width: 1)),
        ),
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
    );
  }
}

class _NavDest {
  final IconData icon, selectedIcon;
  final String label, route;
  const _NavDest(this.icon, this.selectedIcon, this.label, this.route);
}
