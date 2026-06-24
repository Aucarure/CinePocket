import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/rating.dart';
import '../../../providers/movie_provider.dart';
import '../../../providers/user_provider.dart';

class UserRatingsPage extends ConsumerWidget {
  const UserRatingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('No hay sesión activa',
            style: TextStyle(color: AppColors.textSecondary))),
      );
    }

    final ratingsAsync = ref.watch(userRatingsProvider(user.id!));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mis Calificaciones',
                style: Theme.of(context).textTheme.headlineMedium),
            ratingsAsync.when(
              data: (r) => Text('${r.length} películas calificadas',
                  style: Theme.of(context).textTheme.bodySmall),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
      body: ratingsAsync.when(
        data: (ratings) {
          if (ratings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_outline,
                      color: AppColors.textTertiary, size: 64),
                  SizedBox(height: 12),
                  Text('Aún no has calificado películas.',
                      style: TextStyle(color: AppColors.textSecondary)),
                  Text('Explora el catálogo y deja tu opinión.',
                      style: TextStyle(
                          color: AppColors.textTertiary, fontSize: 12)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: ratings.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 72),
            itemBuilder: (context, i) => _RatingTile(
              rating: ratings[i],
              onDelete: () => _confirmDelete(context, ref, user.id!, ratings[i]),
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

  void _confirmDelete(
      BuildContext context, WidgetRef ref, int userId, Rating rating) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('¿Eliminar calificación?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Se eliminará tu calificación de "${rating.tituloPelicula}".',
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
                  .deleteUserRating(userId, rating.peliculaId);
              ref.invalidate(userRatingsProvider(userId));
              ref.invalidate(userStatsProvider(userId));
              ref.invalidate(ratingsProvider);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _RatingTile extends StatelessWidget {
  final Rating rating;
  final VoidCallback onDelete;
  const _RatingTile({required this.rating, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: rating.posterPath != null
            ? CachedNetworkImage(
                imageUrl:
                    '${AppConstants.tmdbImageW92}${rating.posterPath}',
                width: 44,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (_, __) => _placeholder,
                errorWidget: (_, __, ___) => _placeholder,
              )
            : _placeholder,
      ),
      title: Text(
        rating.tituloPelicula ?? '—',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rating.anio != null && rating.anio!.isNotEmpty)
            Text(rating.anio!,
                style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Row(children: [
            ...List.generate(5, (i) => Icon(
                  i < rating.puntuacion
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: AppColors.gold,
                  size: 16,
                )),
            const SizedBox(width: 6),
            Text(
              '${rating.puntuacion.toStringAsFixed(1)}/5',
              style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ]),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline,
            color: AppColors.textTertiary, size: 20),
        onPressed: onDelete,
      ),
    );
  }

  Widget get _placeholder => Container(
      width: 44,
      height: 60,
      color: AppColors.surfaceVariant,
      child: const Icon(Icons.movie,
          color: AppColors.textTertiary, size: 20));
}
