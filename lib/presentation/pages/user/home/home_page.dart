import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/user_provider.dart';
import '../movie/movie_detail_user_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moviesAsync = ref.watch(activeMoviesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: moviesAsync.when(
        data: (movies) => CustomScrollView(
          slivers: [
            // AppBar
            SliverAppBar(
              floating: true,
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              title: RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                        text: 'Cine',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    TextSpan(
                        text: 'Pocket',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search, color: AppColors.textSecondary),
                  onPressed: () {},
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Featured
                  if (movies.isNotEmpty) _FeaturedBanner(movie: movies.first),

                  const SizedBox(height: 20),
                  _SectionTitle(title: 'Populares'),
                  const SizedBox(height: 12),
                  _HorizontalMovieList(movies: movies),

                  const SizedBox(height: 20),
                  _SectionTitle(title: 'Mejor Calificadas'),
                  const SizedBox(height: 12),
                  _HorizontalMovieList(
                    movies: [...movies]
                      ..sort((a, b) => b.calificacionTmdb
                          .compareTo(a.calificacionTmdb)),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: AppColors.primary))),
      ),
    );
  }
}

// ── Featured Banner ───────────────────────────────────────────────────────────

class _FeaturedBanner extends StatelessWidget {
  final MovieModel movie;
  const _FeaturedBanner({required this.movie});

  @override
  Widget build(BuildContext context) {
    final backdropUrl = movie.backdropPath != null
        ? '${AppConstants.tmdbImageOriginal}${movie.backdropPath}'
        : null;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MovieDetailUserPage(movie: movie)),
      ),
      child: Stack(
        children: [
          SizedBox(
            height: 260,
            width: double.infinity,
            child: backdropUrl != null
                ? CachedNetworkImage(
                    imageUrl: backdropUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        Container(color: AppColors.surfaceCard),
                    errorWidget: (_, __, ___) =>
                        Container(color: AppColors.surfaceCard),
                  )
                : Container(color: AppColors.surfaceCard),
          ),
          // Gradiente
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.6),
                    AppColors.background,
                  ],
                  stops: const [0.3, 0.75, 1.0],
                ),
              ),
            ),
          ),
          // Info
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.titulo,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  if (movie.calificacionTmdb > 0) ...[
                    const Icon(Icons.star_rounded,
                        color: AppColors.gold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${movie.calificacionTmdb.toStringAsFixed(1)}/10',
                      style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (movie.genero.isNotEmpty)
                    Text(movie.genero.split(',').first,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sección horizontal ────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold)),
    );
  }
}

class _HorizontalMovieList extends StatelessWidget {
  final List<MovieModel> movies;
  const _HorizontalMovieList({required this.movies});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _MovieCard(
          movie: movies[i],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => MovieDetailUserPage(movie: movies[i])),
          ),
        ),
      ),
    );
  }
}

class _MovieCard extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;
  const _MovieCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 110,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: movie.posterPath != null
                  ? CachedNetworkImage(
                      imageUrl:
                          '${AppConstants.tmdbImageW500}${movie.posterPath}',
                      width: 110,
                      height: 150,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          width: 110,
                          height: 150,
                          color: AppColors.surfaceCard),
                      errorWidget: (_, __, ___) => _placeholder,
                    )
                  : _placeholder,
            ),
            const SizedBox(height: 6),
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
                    color: AppColors.gold, size: 11),
                const SizedBox(width: 2),
                Text(
                  movie.calificacionTmdb.toStringAsFixed(1),
                  style: const TextStyle(
                      color: AppColors.gold, fontSize: 11),
                ),
              ]),
          ],
        ),
      ),
    );
  }

  Widget get _placeholder => Container(
      width: 110, height: 150, color: AppColors.surfaceCard,
      child: const Icon(Icons.movie, color: AppColors.textTertiary));
}
