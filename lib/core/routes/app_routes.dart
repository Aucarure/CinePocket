import 'package:go_router/go_router.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/admin/admin_shell.dart';
import '../../presentation/pages/admin/dashboard/dashboard_page.dart';
import '../../presentation/pages/admin/movies/movies_page.dart';
import '../../presentation/pages/admin/users/users_page.dart';
import '../../presentation/pages/admin/ratings/ratings_page.dart';
import '../../presentation/pages/admin/genres/genres_page.dart';
import '../../presentation/pages/user/user_shell.dart';
import '../../presentation/pages/user/home/home_page.dart';
import '../../presentation/pages/user/explore/explore_page.dart';
import '../../presentation/pages/user/ratings/user_ratings_page.dart';
import '../../presentation/pages/user/favorites/favorites_page.dart';
import '../../presentation/pages/user/profile/profile_page.dart';

class AppRoutes {
  AppRoutes._();

  // Auth
  static const String login = '/login';

  // Admin
  static const String adminDashboard  = '/admin/dashboard';
  static const String adminMovies     = '/admin/movies';
  static const String adminUsers      = '/admin/users';
  static const String adminRatings    = '/admin/ratings';
  static const String adminGenres     = '/admin/genres';

  // User
  static const String userHome      = '/user/home';
  static const String userExplore   = '/user/explore';
  static const String userRatings   = '/user/ratings';
  static const String userFavorites = '/user/favorites';
  static const String userProfile   = '/user/profile';

  static final router = GoRouter(
    initialLocation: login,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: login,
        builder: (context, state) => const LoginPage(),
      ),

      // ── Admin shell ───────────────────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(path: adminDashboard, builder: (_, __) => const DashboardPage()),
          GoRoute(path: adminMovies,    builder: (_, __) => const MoviesPage()),
          GoRoute(path: adminUsers,     builder: (_, __) => const UsersPage()),
          GoRoute(path: adminRatings,   builder: (_, __) => const RatingsPage()),
          GoRoute(path: adminGenres,    builder: (_, __) => const GenresPage()),
        ],
      ),

      // ── User shell ────────────────────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => UserShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(path: userHome,      builder: (_, __) => const HomePage()),
          GoRoute(path: userExplore,   builder: (_, __) => const ExplorePage()),
          GoRoute(path: userRatings,   builder: (_, __) => const UserRatingsPage()),
          GoRoute(path: userFavorites, builder: (_, __) => const FavoritesPage()),
          GoRoute(path: userProfile,   builder: (_, __) => const ProfilePage()),
        ],
      ),
    ],
  );
}
