import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/sqlite_local_datasource.dart';
import '../../data/datasources/remote/tmdb_remote_datasource.dart';
import '../../data/models/movie_model.dart';
import '../../domain/entities/genre.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/user.dart';

// ── Datasource providers (singletons) ────────────────────────────────────────

final localDsProvider = Provider<SqliteLocalDatasource>(
  (_) => SqliteLocalDatasource(),
);

final remoteDsProvider = Provider<TmdbRemoteDatasource>(
  (_) => TmdbRemoteDatasource(),
);

// ── Dashboard stats ───────────────────────────────────────────────────────────

class DashboardStats {
  final int totalMovies;
  final int activeMovies;
  final int totalUsers;
  final int totalRatings;
  final double avgRating;

  const DashboardStats({
    required this.totalMovies,
    required this.activeMovies,
    required this.totalUsers,
    required this.totalRatings,
    required this.avgRating,
  });
}

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final ds = ref.read(localDsProvider);
  final results = await Future.wait([
    ds.countMovies(),
    ds.countMovies(estado: 'Activa'),
    ds.countUsers(),
    ds.countRatings(),
    ds.avgRating(),
  ]);
  return DashboardStats(
    totalMovies: results[0] as int,
    activeMovies: results[1] as int,
    totalUsers: results[2] as int,
    totalRatings: results[3] as int,
    avgRating: results[4] as double,
  );
});

// ── Películas por mes (para la gráfica de línea) ─────────────────────────────

class MonthStat {
  final String label;
  final int count;
  const MonthStat(this.label, this.count);
}

final moviesByMonthProvider = FutureProvider<List<MonthStat>>((ref) async {
  final rows = await ref.read(localDsProvider).getMoviesByMonth();

  final Map<String, int> byMonth = {for (final r in rows) r.mes: r.total};

  const names = ['Ene','Feb','Mar','Abr','May','Jun',
                  'Jul','Ago','Sep','Oct','Nov','Dic'];
  final now = DateTime.now();

  return List.generate(6, (i) {
    final d   = DateTime(now.year, now.month - 5 + i);
    final key = '${d.year}-${d.month.toString().padLeft(2, '0')}';
    return MonthStat(names[d.month - 1], byMonth[key] ?? 0);
  });
});

// ── Películas locales ─────────────────────────────────────────────────────────

/// Filtro activo: 'Todas' | 'Activa' | 'Inactiva'
final movieFilterProvider = StateProvider<String>((ref) => 'Todas');

/// Query de búsqueda local
final movieLocalQueryProvider = StateProvider<String>((ref) => '');

final localMoviesProvider = FutureProvider<List<MovieModel>>((ref) async {
  final ds = ref.read(localDsProvider);
  final filter = ref.watch(movieFilterProvider);
  final query = ref.watch(movieLocalQueryProvider);

  if (query.trim().isNotEmpty) return ds.searchMovies(query.trim());
  return ds.getMovies(estado: filter == 'Todas' ? null : filter);
});

final recentMoviesProvider = FutureProvider<List<MovieModel>>((ref) async {
  final ds = ref.read(localDsProvider);
  final all = await ds.getMovies();
  return all.take(5).toList();
});

// ── Usuarios ──────────────────────────────────────────────────────────────────

final usersProvider = FutureProvider<List<AppUser>>((ref) async {
  return ref.read(localDsProvider).getUsers();
});

// ── Calificaciones ────────────────────────────────────────────────────────────

final ratingsProvider = FutureProvider<List<Rating>>((ref) async {
  return ref.read(localDsProvider).getRatings();
});

// ── Géneros ───────────────────────────────────────────────────────────────────

final genresProvider = FutureProvider<List<Genre>>((ref) async {
  return ref.read(localDsProvider).getGenres();
});

// ── Búsqueda TMDB ─────────────────────────────────────────────────────────────

/// Query de búsqueda remota en TMDB
final tmdbQueryProvider = StateProvider<String>((ref) => '');

final tmdbSearchProvider = FutureProvider<List<MovieModel>>((ref) async {
  final query = ref.watch(tmdbQueryProvider).trim();
  if (query.isEmpty) return [];
  return ref.read(remoteDsProvider).searchMovies(query);
});

/// Detalle completo de una película TMDB (carga géneros)
final tmdbDetailProvider =
    FutureProvider.family<MovieModel, int>((ref, tmdbId) async {
  return ref.read(remoteDsProvider).getMovieDetail(tmdbId);
});
