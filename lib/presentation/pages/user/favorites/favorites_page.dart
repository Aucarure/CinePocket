import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';
import '../../../providers/user_provider.dart';
import '../movie/movie_detail_user_page.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
            child: Text('No hay sesión activa',
                style: TextStyle(color: AppColors.textSecondary))),
      );
    }

    final favsAsync = ref.watch(userFavoritesProvider(user.id!));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Favoritos',
                style: Theme.of(context).textTheme.headlineMedium),
            favsAsync.when(
              data: (f) => Text('${f.length} películas guardadas',
                  style: Theme.of(context).textTheme.bodySmall),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
      body: favsAsync.when(
        data: (movies) {
          if (movies.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_outline,
                      color: AppColors.textTertiary, size: 64),
                  SizedBox(height: 12),
                  Text('No tienes películas favoritas aún.',
                      style: TextStyle(color: AppColors.textSecondary)),
                  Text('Agrega películas desde el detalle.',
                      style: TextStyle(
                          color: AppColors.textTertiary, fontSize: 12)),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.58,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
            ),
            itemCount: movies.length,
            itemBuilder: (context, i) => _FavCard(
              movie: movies[i],
              userId: user.id!,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) =>
                        MovieDetailUserPage(movie: movies[i])),
              ),
            ),
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: AppColors.primary))),
      ),
    );
  }
}

class _FavCard extends ConsumerWidget {
  final MovieModel movie;
  final int userId;
  final VoidCallback onTap;
  const _FavCard(
      {required this.movie, required this.userId, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _confirmRemove(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: movie.posterPath != null
                      ? CachedNetworkImage(
                          imageUrl:
                              '${AppConstants.tmdbImageW500}${movie.posterPath}',
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: AppColors.surfaceCard),
                          errorWidget: (_, __, ___) => Container(
                              color: AppColors.surfaceCard,
                              child: const Icon(Icons.movie,
                                  color: AppColors.textTertiary)),
                        )
                      : Container(
                          color: AppColors.surfaceCard,
                          child: const Icon(Icons.movie,
                              color: AppColors.textTertiary)),
                ),
                const Positioned(
                  top: 4,
                  right: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: Colors.black54, shape: BoxShape.circle),
                    child: Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(Icons.favorite,
                          color: AppColors.primary, size: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            movie.titulo,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (movie.calificacionTmdb > 0)
            Row(children: [
              const Icon(Icons.star_rounded,
                  color: AppColors.gold, size: 10),
              const SizedBox(width: 2),
              Text(movie.calificacionTmdb.toStringAsFixed(1),
                  style: const TextStyle(
                      color: AppColors.gold, fontSize: 10)),
            ]),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context, WidgetRef ref) {
    if (movie.id == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('¿Quitar de favoritos?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Se quitará "${movie.titulo}" de tus favoritos.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref
                  .read(localDsProvider)
                  .removeFavorite(userId, movie.id!);
              ref.invalidate(userFavoritesProvider(userId));
              ref.invalidate(isFavoriteProvider(
                  (userId: userId, movieId: movie.id!)));
              ref.invalidate(userStatsProvider(userId));
            },
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
  }
}
