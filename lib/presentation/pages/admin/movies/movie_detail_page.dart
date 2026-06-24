import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';
import 'edit_movie_page.dart';

class MovieDetailPage extends ConsumerStatefulWidget {
  final MovieModel movie;
  const MovieDetailPage({super.key, required this.movie});

  @override
  ConsumerState<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends ConsumerState<MovieDetailPage> {
  late MovieModel _movie;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
  }

  void _invalidateProviders() {
    ref.invalidate(localMoviesProvider);
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(recentMoviesProvider);
  }

  Future<void> _toggleEstado() async {
    if (_movie.id == null) return;
    await ref.read(localDsProvider).toggleEstado(_movie.id!, _movie.estado);
    setState(() {
      _movie = _movie.copyWith(
        estado: _movie.isActive ? 'Inactiva' : 'Activa',
      );
    });
    _invalidateProviders();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('¿Eliminar película?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Se eliminará "${_movie.titulo}" y todas sus calificaciones. No se puede deshacer.',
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

    if (ok == true && _movie.id != null && mounted) {
      await ref.read(localDsProvider).deleteMovie(_movie.id!);
      _invalidateProviders();
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _goEdit() async {
    final updated = await Navigator.of(context).push<MovieModel>(
      MaterialPageRoute(builder: (_) => EditMoviePage(movie: _movie)),
    );
    if (updated != null) setState(() => _movie = updated);
  }

  @override
  Widget build(BuildContext context) {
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
          // ── Header con backdrop ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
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
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: Colors.white, size: 20),
                    onPressed: _goEdit,
                    tooltip: 'Editar',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.primary, size: 20),
                    onPressed: _delete,
                    tooltip: 'Eliminar',
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Backdrop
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

                  // Gradiente oscuro inferior
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Color(0xCC000000),
                          Color(0xFF0A0A0A),
                        ],
                        stops: [0.0, 0.4, 0.75, 1.0],
                      ),
                    ),
                  ),

                  // Póster + info básica al pie del header
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Póster
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: posterUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: posterUrl,
                                  width: 80,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => _posterPlaceholder,
                                  errorWidget: (_, __, ___) =>
                                      _posterPlaceholder,
                                )
                              : _posterPlaceholder,
                        ),
                        const SizedBox(width: 14),

                        // Título y meta chips
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _movie.titulo,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  if (_movie.year > 0)
                                    _MetaChip(
                                        text: _movie.year.toString()),
                                  if (_movie.duracion != null &&
                                      _movie.duracion! > 0)
                                    _MetaChip(
                                        text: '${_movie.duracion} min'),
                                  if (_movie.genero.isNotEmpty)
                                    _MetaChip(text: _movie.genero),
                                ],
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

          // ── Cuerpo ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating + Estado
                  Row(
                    children: [
                      if (_movie.calificacionTmdb > 0) ...[
                        const Icon(Icons.star_rounded,
                            color: AppColors.gold, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          _movie.calificacionTmdb.toStringAsFixed(1),
                          style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        const Text('/10',
                            style: TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 13)),
                        const SizedBox(width: 16),
                      ],

                      // Badge de estado tappable
                      GestureDetector(
                        onTap: _toggleEstado,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _movie.isActive
                                ? AppColors.success15
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _movie.isActive
                                  ? AppColors.success
                                  : AppColors.divider,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _movie.isActive
                                    ? Icons.check_circle_outline
                                    : Icons.block_outlined,
                                color: _movie.isActive
                                    ? AppColors.success
                                    : AppColors.textTertiary,
                                size: 15,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _movie.estado,
                                style: TextStyle(
                                  color: _movie.isActive
                                      ? AppColors.success
                                      : AppColors.textTertiary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.touch_app_outlined,
                                  size: 13,
                                  color: _movie.isActive
                                      ? AppColors.success
                                      : AppColors.textTertiary),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Año de estreno
                      if (_movie.fechaEstreno.isNotEmpty)
                        Text(
                          _movie.fechaEstreno.length >= 4
                              ? _movie.fechaEstreno.substring(0, 4)
                              : _movie.fechaEstreno,
                          style: const TextStyle(
                              color: AppColors.textTertiary, fontSize: 13),
                        ),
                    ],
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
                    Text(
                      _movie.descripcion,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Info técnica
                  _InfoGrid(movie: _movie),

                  const SizedBox(height: 32),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: 20),

                  // Botones de acción
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _goEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Editar película'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _delete,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Eliminar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surfaceCard,
                          foregroundColor: AppColors.primary,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget get _posterPlaceholder => Container(
      width: 80,
      height: 120,
      color: AppColors.surfaceVariant,
      child: const Icon(Icons.movie,
          color: AppColors.textTertiary, size: 32));
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _MetaChip extends StatelessWidget {
  final String text;
  const _MetaChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 12)),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final MovieModel movie;
  const _InfoGrid({required this.movie});

  @override
  Widget build(BuildContext context) {
    final items = <_InfoItem>[
      if (movie.genero.isNotEmpty) _InfoItem('Género', movie.genero),
      if (movie.duracion != null && movie.duracion! > 0)
        _InfoItem('Duración', '${movie.duracion} minutos'),
      if (movie.fechaEstreno.isNotEmpty)
        _InfoItem('Estreno', movie.fechaEstreno),
      if (movie.tmdbId != null) _InfoItem('TMDB ID', '#${movie.tmdbId}'),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Información',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 90,
                    child: Text(item.label,
                        style: const TextStyle(
                            color: AppColors.textTertiary, fontSize: 13)),
                  ),
                  Expanded(
                    child: Text(item.value,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}
