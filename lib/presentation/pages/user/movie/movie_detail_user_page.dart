import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';
import '../../../providers/user_provider.dart';

class MovieDetailUserPage extends ConsumerStatefulWidget {
  final MovieModel movie;
  const MovieDetailUserPage({super.key, required this.movie});

  @override
  ConsumerState<MovieDetailUserPage> createState() =>
      _MovieDetailUserPageState();
}

class _MovieDetailUserPageState extends ConsumerState<MovieDetailUserPage> {
  late MovieModel _movie;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
  }

  int? get _userId => ref.read(currentUserProvider)?.id;

  void _openRatingSheet(double? current) {
    if (_userId == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _RatingSheet(
        movieTitle: _movie.titulo,
        currentRating: current,
        onRate: (score) async {
          await ref
              .read(localDsProvider)
              .rateMovie(_userId!, _movie.id!, score);
          ref.invalidate(
              userMovieRatingProvider((userId: _userId!, movieId: _movie.id!)));
          ref.invalidate(userRatingsProvider(_userId!));
          ref.invalidate(userStatsProvider(_userId!));
          ref.invalidate(ratingsProvider);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('¡Calificación guardada!'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = _userId;
    final ratingAsync = userId != null && _movie.id != null
        ? ref.watch(userMovieRatingProvider(
            (userId: userId, movieId: _movie.id!)))
        : const AsyncData<double?>(null);
    final favAsync = userId != null && _movie.id != null
        ? ref.watch(
            isFavoriteProvider((userId: userId, movieId: _movie.id!)))
        : const AsyncData<bool>(false);

    final backdropUrl = _movie.backdropPath != null
        ? '${AppConstants.tmdbImageOriginal}${_movie.backdropPath}'
        : null;
    final posterUrl = _movie.posterPath != null
        ? '${AppConstants.tmdbImageW500}${_movie.posterPath}'
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              favAsync.when(
                data: (isFav) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_outline,
                        color: isFav ? AppColors.primary : Colors.white,
                        size: 20,
                      ),
                      onPressed: userId == null || _movie.id == null
                          ? null
                          : () async {
                              if (isFav) {
                                await ref
                                    .read(localDsProvider)
                                    .removeFavorite(userId, _movie.id!);
                              } else {
                                await ref
                                    .read(localDsProvider)
                                    .addFavorite(userId, _movie.id!);
                              }
                              ref.invalidate(isFavoriteProvider(
                                  (userId: userId, movieId: _movie.id!)));
                              ref.invalidate(userFavoritesProvider(userId));
                              ref.invalidate(userStatsProvider(userId));
                            },
                    ),
                  ),
                ),
                loading: () => const SizedBox(width: 48),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  backdropUrl != null
                      ? CachedNetworkImage(
                          imageUrl: backdropUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: AppColors.surfaceCard),
                          errorWidget: (_, __, ___) =>
                              Container(color: AppColors.surfaceCard),
                        )
                      : Container(color: AppColors.surfaceCard),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0xCC000000),
                          Color(0xFF0A0A0A),
                        ],
                        stops: [0.4, 0.75, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (posterUrl != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: posterUrl,
                              width: 70,
                              height: 105,
                              fit: BoxFit.cover,
                            ),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_movie.titulo,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      height: 1.2)),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  if (_movie.year > 0)
                                    _movie.year.toString(),
                                  if (_movie.duracion != null &&
                                      _movie.duracion! > 0)
                                    '${_movie.duracion} min',
                                  if (_movie.genero.isNotEmpty)
                                    _movie.genero.split(',').first.trim(),
                                ].join(' · '),
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Cuerpo
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TMDB rating
                  if (_movie.calificacionTmdb > 0)
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.gold, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${_movie.calificacionTmdb.toStringAsFixed(1)}/10',
                        style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      const Text('TMDB',
                          style: TextStyle(
                              color: AppColors.textTertiary, fontSize: 12)),
                    ]),

                  const SizedBox(height: 12),

                  // Tu calificación
                  ratingAsync.when(
                    data: (rating) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tu calificación',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        const SizedBox(height: 6),
                        Row(children: [
                          _StarRow(rating: rating),
                          const SizedBox(width: 10),
                          if (rating != null)
                            Text(
                              '${rating.toStringAsFixed(1)}/5',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13),
                            ),
                        ]),
                      ],
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 16),

                  // Botones
                  ratingAsync.when(
                    data: (rating) => Row(children: [
                      favAsync.when(
                        data: (isFav) => Expanded(
                          child: OutlinedButton.icon(
                            onPressed: userId == null || _movie.id == null
                                ? null
                                : () async {
                                    if (isFav) {
                                      await ref
                                          .read(localDsProvider)
                                          .removeFavorite(userId, _movie.id!);
                                    } else {
                                      await ref
                                          .read(localDsProvider)
                                          .addFavorite(userId, _movie.id!);
                                    }
                                    ref.invalidate(isFavoriteProvider((
                                        userId: userId,
                                        movieId: _movie.id!)));
                                    ref.invalidate(
                                        userFavoritesProvider(userId));
                                    ref.invalidate(userStatsProvider(userId));
                                  },
                            icon: Icon(
                              isFav
                                  ? Icons.favorite
                                  : Icons.favorite_outline,
                              size: 18,
                            ),
                            label: Text(isFav ? 'En favoritos' : 'Favorito'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  isFav ? AppColors.primary : AppColors.textSecondary,
                              side: BorderSide(
                                  color: isFav
                                      ? AppColors.primary
                                      : AppColors.divider),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        loading: () => const Expanded(child: SizedBox()),
                        error: (_, __) => const Expanded(child: SizedBox()),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openRatingSheet(rating),
                          icon: const Icon(Icons.star_outline, size: 18),
                          label: Text(rating == null ? 'Calificar' : 'Cambiar'),
                          style: ElevatedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12)),
                        ),
                      ),
                    ]),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: 16),

                  // Sinopsis
                  if (_movie.descripcion.isNotEmpty) ...[
                    const Text('Sinopsis',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(_movie.descripcion,
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.6)),
                    const SizedBox(height: 20),
                  ],

                  // Info técnica
                  if (_movie.genero.isNotEmpty || _movie.fechaEstreno.isNotEmpty)
                    _InfoSection(movie: _movie),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _StarRow extends StatelessWidget {
  final double? rating;
  const _StarRow({this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = rating != null && i < rating!;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: filled ? AppColors.gold : AppColors.textTertiary,
          size: 22,
        );
      }),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final MovieModel movie;
  const _InfoSection({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Información',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (movie.genero.isNotEmpty) _row('Género', movie.genero),
        if (movie.duracion != null && movie.duracion! > 0)
          _row('Duración', '${movie.duracion} minutos'),
        if (movie.fechaEstreno.isNotEmpty)
          _row('Estreno', movie.fechaEstreno),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textTertiary, fontSize: 13))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13))),
        ]),
      );
}

// ── Rating bottom sheet ───────────────────────────────────────────────────────

class _RatingSheet extends StatefulWidget {
  final String movieTitle;
  final double? currentRating;
  final Future<void> Function(double score) onRate;

  const _RatingSheet({
    required this.movieTitle,
    required this.currentRating,
    required this.onRate,
  });

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  late double _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentRating ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text('Califica esta película',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(widget.movieTitle,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          // Estrellas seleccionables
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final starVal = (i + 1).toDouble();
              return GestureDetector(
                onTap: () => setState(() => _selected = starVal),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    _selected >= starVal
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: _selected >= starVal
                        ? AppColors.gold
                        : AppColors.textTertiary,
                    size: 42,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            _selected > 0 ? '${_selected.toStringAsFixed(0)}/5 estrellas' : 'Toca para calificar',
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _selected == 0 || _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      final nav = Navigator.of(context);
                      await widget.onRate(_selected);
                      if (mounted) nav.pop();
                    },
              child: _saving
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Text('Guardar calificación'),
            ),
          ),
        ],
      ),
    );
  }
}
