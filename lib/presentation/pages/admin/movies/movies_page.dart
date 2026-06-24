import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';
import 'add_movie_page.dart';
import 'edit_movie_page.dart';
import 'movie_detail_page.dart';

class MoviesPage extends ConsumerStatefulWidget {
  const MoviesPage({super.key});

  @override
  ConsumerState<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends ConsumerState<MoviesPage> {
  final _searchCtrl = TextEditingController();

  static const _filters = ['Todas', 'Activa', 'Inactiva'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    ref.read(movieLocalQueryProvider.notifier).state = value;
  }

  void _onFilterChanged(String filter) {
    ref.read(movieFilterProvider.notifier).state = filter;
    ref.read(movieLocalQueryProvider.notifier).state = '';
    _searchCtrl.clear();
  }

  Future<void> _confirmDelete(MovieModel movie) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('¿Eliminar película?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Esta acción eliminará "${movie.titulo}" y todas sus calificaciones. No se puede deshacer.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (ok == true && movie.id != null) {
      await ref.read(localDsProvider).deleteMovie(movie.id!);
      ref.invalidate(localMoviesProvider);
      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(recentMoviesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('"${movie.titulo}" eliminada'),
          backgroundColor: AppColors.surfaceCard,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  Future<void> _toggleEstado(MovieModel movie) async {
    if (movie.id == null) return;
    await ref.read(localDsProvider).toggleEstado(movie.id!, movie.estado);
    ref.invalidate(localMoviesProvider);
    ref.invalidate(dashboardStatsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final moviesAsync = ref.watch(localMoviesProvider);
    final filter      = ref.watch(movieFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Películas',
                style: Theme.of(context).textTheme.headlineMedium),
            Text('Gestiona tu catálogo',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddMoviePage()),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nueva película'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                textStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Buscar película...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: 8),
              itemBuilder: (context, i) => FilterChip(
                label: Text(_filters[i]),
                selected: filter == _filters[i],
                onSelected: (_) => _onFilterChanged(_filters[i]),
                selectedColor: AppColors.primary20,
                labelStyle: TextStyle(
                  color: filter == _filters[i]
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontWeight: filter == _filters[i]
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          Expanded(
            child: moviesAsync.when(
              data: (movies) {
                if (movies.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie_outlined,
                            color: AppColors.textTertiary, size: 64),
                        SizedBox(height: 12),
                        Text('No hay películas',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16)),
                        Text(
                            'Usa el botón "Nueva película" para agregar desde TMDB',
                            style: TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 12)),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: movies.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (context, i) => _MovieTile(
                    movie: movies[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MovieDetailPage(movie: movies[i]),
                      ),
                    ),
                    onDelete: () => _confirmDelete(movies[i]),
                    onToggle: () => _toggleEstado(movies[i]),
                  ),
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary)),
              error: (e, _) => Center(
                child: Text('Error: $e',
                    style:
                        const TextStyle(color: AppColors.primary)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieTile extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _MovieTile({
    required this.movie,
    required this.onTap,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: movie.posterPath != null
            ? CachedNetworkImage(
                imageUrl:
                    '${AppConstants.tmdbImageW92}${movie.posterPath}',
                width: 44,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (_, __) => _placeholder,
                errorWidget: (_, __, ___) => _placeholder,
              )
            : _placeholder,
      ),
      title: Text(movie.titulo,
          style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text('${movie.year} · ${movie.genero}',
          style: Theme.of(context).textTheme.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (movie.calificacionTmdb > 0)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.gold, size: 13),
                  const SizedBox(width: 2),
                  Text(movie.calificacionTmdb.toStringAsFixed(1),
                      style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ]),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: movie.isActive
                        ? AppColors.success15
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    movie.estado,
                    style: TextStyle(
                        color: movie.isActive
                            ? AppColors.success
                            : AppColors.textTertiary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => EditMoviePage(movie: movie)),
            ),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 18, color: AppColors.primary),
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
          ),
        ],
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
