import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/rating.dart';
import '../../../providers/movie_provider.dart';

class RatingsPage extends ConsumerWidget {
  const RatingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratingsAsync = ref.watch(ratingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Calificaciones',
                style: Theme.of(context).textTheme.headlineMedium),
            Text('Revisa las calificaciones de los usuarios',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Buscar película o usuario...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ratingsAsync.when(
              data: (ratings) {
                if (ratings.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star_outline,
                            color: AppColors.textTertiary, size: 64),
                        SizedBox(height: 12),
                        Text('No hay calificaciones aún.',
                            style:
                                TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: ratings.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (context, i) => _RatingTile(
                    rating: ratings[i],
                    onDelete: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.surfaceCard,
                          title: const Text('¿Eliminar calificación?',
                              style:
                                  TextStyle(color: AppColors.textPrimary)),
                          content: const Text(
                              'Esta acción no se puede deshacer.',
                              style: TextStyle(
                                  color: AppColors.textSecondary)),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, false),
                                child: const Text('Cancelar')),
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(ctx, true),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && ratings[i].id != null) {
                        await ref
                            .read(localDsProvider)
                            .deleteRating(ratings[i].id!);
                        ref.invalidate(ratingsProvider);
                        ref.invalidate(dashboardStatsProvider);
                      }
                    },
                  ),
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary)),
              error: (e, _) => Center(
                  child: Text('Error: $e',
                      style:
                          const TextStyle(color: AppColors.primary))),
            ),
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
    final stars = (rating.puntuacion / 2).round().clamp(0, 5);

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
      title: Text(rating.tituloPelicula ?? 'Película desconocida',
          style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(rating.nombreUsuario ?? 'Usuario desconocido',
          style: Theme.of(context).textTheme.bodySmall),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              5,
              (i) => Icon(
                Icons.star_rounded,
                size: 13,
                color:
                    i < stars ? AppColors.gold : AppColors.surfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${rating.puntuacion.toStringAsFixed(0)}/10',
            style: const TextStyle(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
          if (rating.fecha != null)
            Text(
              rating.fecha!.length >= 10
                  ? rating.fecha!.substring(0, 10)
                  : rating.fecha!,
              style: const TextStyle(
                  color: AppColors.textTertiary, fontSize: 10),
            ),
        ],
      ),
      onLongPress: onDelete,
    );
  }

  Widget get _placeholder => Container(
      width: 44,
      height: 60,
      color: AppColors.surfaceVariant,
      child: const Icon(Icons.movie,
          color: AppColors.textTertiary, size: 20));
}
