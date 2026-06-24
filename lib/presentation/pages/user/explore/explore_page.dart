import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';
import '../../../providers/user_provider.dart';
import '../movie/movie_detail_user_page.dart';

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moviesAsync  = ref.watch(activeMoviesProvider);
    final genresAsync  = ref.watch(genresProvider);
    final selectedGenre = ref.watch(userGenreFilterProvider);
    final query         = ref.watch(userSearchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Explorar',
            style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: Column(
        children: [
          // Buscador
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              onChanged: (v) =>
                  ref.read(userSearchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Buscar película...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(userSearchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Filtros de género
          genresAsync.when(
            data: (genres) {
              final withMovies = genres
                  .where((g) => g.cantidadPeliculas > 0)
                  .toList();
              if (withMovies.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  itemCount: withMovies.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final label = i == 0 ? 'Todos' : withMovies[i - 1].nombre;
                    final value = i == 0 ? '' : withMovies[i - 1].nombre;
                    final selected = selectedGenre == value;
                    return FilterChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => ref
                          .read(userGenreFilterProvider.notifier)
                          .state = value,
                      selectedColor: AppColors.primary20,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const SizedBox(height: 44),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const Divider(height: 1),

          // Grid de películas
          Expanded(
            child: moviesAsync.when(
              data: (movies) {
                if (movies.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            color: AppColors.textTertiary, size: 64),
                        const SizedBox(height: 12),
                        Text(
                          query.isNotEmpty
                              ? 'Sin resultados para "$query"'
                              : 'No hay películas disponibles',
                          style: const TextStyle(
                              color: AppColors.textSecondary),
                        ),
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
                  itemBuilder: (context, i) => _GridMovieCard(
                    movie: movies[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              MovieDetailUserPage(movie: movies[i])),
                    ),
                  ),
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary)),
              error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: const TextStyle(
                          color: AppColors.primary))),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridMovieCard extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;
  const _GridMovieCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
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
              Text(
                movie.calificacionTmdb.toStringAsFixed(1),
                style: const TextStyle(
                    color: AppColors.gold, fontSize: 10),
              ),
            ]),
        ],
      ),
    );
  }
}
