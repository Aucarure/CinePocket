import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/movie_model.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/user.dart';
import 'movie_provider.dart';

// ── Usuario autenticado ───────────────────────────────────────────────────────

final currentUserProvider = StateProvider<AppUser?>((ref) => null);

// ── Películas para el módulo usuario ─────────────────────────────────────────

final userSearchQueryProvider = StateProvider<String>((ref) => '');
final userGenreFilterProvider  = StateProvider<String>((ref) => '');

final activeMoviesProvider = FutureProvider<List<MovieModel>>((ref) async {
  final ds    = ref.read(localDsProvider);
  final query = ref.watch(userSearchQueryProvider);
  final genero = ref.watch(userGenreFilterProvider);
  return ds.getActiveMovies(
    query:  query.trim().isEmpty ? null : query.trim(),
    genero: genero.isEmpty ? null : genero,
  );
});

// ── Favoritos ─────────────────────────────────────────────────────────────────

final userFavoritesProvider =
    FutureProvider.family<List<MovieModel>, int>((ref, userId) async {
  return ref.read(localDsProvider).getFavorites(userId);
});

final isFavoriteProvider =
    FutureProvider.family<bool, ({int userId, int movieId})>((ref, args) async {
  return ref.read(localDsProvider).isFavorite(args.userId, args.movieId);
});

// ── Calificaciones ────────────────────────────────────────────────────────────

final userRatingsProvider =
    FutureProvider.family<List<Rating>, int>((ref, userId) async {
  return ref.read(localDsProvider).getUserRatings(userId);
});

final userMovieRatingProvider =
    FutureProvider.family<double?, ({int userId, int movieId})>(
        (ref, args) async {
  return ref.read(localDsProvider).getUserRating(args.userId, args.movieId);
});

// ── Estadísticas del perfil ───────────────────────────────────────────────────

class UserStats {
  final int ratedCount;
  final double avgRating;
  final int favCount;
  const UserStats(
      {required this.ratedCount,
      required this.avgRating,
      required this.favCount});
}

final userStatsProvider =
    FutureProvider.family<UserStats, int>((ref, userId) async {
  final s = await ref.read(localDsProvider).getUserStats(userId);
  return UserStats(
      ratedCount: s.ratedCount, avgRating: s.avgRating, favCount: s.favCount);
});
