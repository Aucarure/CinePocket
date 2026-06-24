import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';

class AddMoviePage extends ConsumerStatefulWidget {
  const AddMoviePage({super.key});

  @override
  ConsumerState<AddMoviePage> createState() => _AddMoviePageState();
}

class _AddMoviePageState extends ConsumerState<AddMoviePage> {
  final _searchCtrl = TextEditingController();
  final _formKey    = GlobalKey<FormState>();

  // Campos del formulario
  final _titleCtrl  = TextEditingController();
  final _descCtrl   = TextEditingController();
  final _genreCtrl  = TextEditingController();
  final _yearCtrl   = TextEditingController();
  final _duraCtrl   = TextEditingController();
  final _ratingCtrl = TextEditingController();

  MovieModel? _selected;  // película seleccionada de TMDB
  bool _estadoActiva = true;
  bool _saving = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _genreCtrl.dispose();
    _yearCtrl.dispose();
    _duraCtrl.dispose();
    _ratingCtrl.dispose();
    super.dispose();
  }

  void _doSearch() {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    ref.read(tmdbQueryProvider.notifier).state = q;
  }

  void _selectMovie(MovieModel movie) async {
    // Carga el detalle para obtener los géneros completos
    final detail = await ref.read(tmdbDetailProvider(movie.tmdbId!).future);
    if (!mounted) return;
    setState(() {
      _selected = detail;
      _titleCtrl.text  = detail.titulo;
      _descCtrl.text   = detail.descripcion;
      _genreCtrl.text  = detail.genero;
      _yearCtrl.text   = detail.year.toString();
      _duraCtrl.text   = detail.duracion?.toString() ?? '';
      _ratingCtrl.text = detail.calificacionTmdb.toStringAsFixed(1);
      _estadoActiva    = true;
    });
  }

  Future<void> _save() async {
    if (_selected == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final movie = _selected!.copyWith(
        titulo:          _titleCtrl.text.trim(),
        descripcion:     _descCtrl.text.trim(),
        genero:          _genreCtrl.text.trim(),
        fechaEstreno:    '${_yearCtrl.text.trim()}-01-01',
        duracion:        int.tryParse(_duraCtrl.text.trim()),
        calificacionTmdb: double.tryParse(_ratingCtrl.text.trim()) ?? 0,
        estado:          _estadoActiva ? 'Activa' : 'Inactiva',
      );

      await ref.read(localDsProvider).insertMovie(movie);

      // Invalida los providers para que recarguen
      ref.invalidate(localMoviesProvider);
      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(recentMoviesProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${movie.titulo}" guardada correctamente'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(tmdbSearchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Agregar Película',
            style: Theme.of(context).textTheme.headlineMedium),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Buscador TMDB ───────────────────────────────────────────────
            Text('Buscar en TMDB',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  onSubmitted: (_) => _doSearch(),
                  decoration: const InputDecoration(
                    hintText: 'Ej: Interstellar',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _doSearch,
                child: const Text('Buscar'),
              ),
            ]),
            const SizedBox(height: 12),

            // ── Resultados TMDB ─────────────────────────────────────────────
            searchAsync.when(
              data: (movies) {
                if (movies.isEmpty &&
                    ref.read(tmdbQueryProvider).isNotEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('Sin resultados',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  );
                }
                if (movies.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${movies.length} resultado(s) — toca para seleccionar',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 200,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: movies.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, i) =>
                            _SearchResultCard(
                              movie: movies[i],
                              isSelected:
                                  _selected?.tmdbId == movies[i].tmdbId,
                              onTap: () => _selectMovie(movies[i]),
                            ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary)),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('Error: $e',
                    style:
                        const TextStyle(color: AppColors.primary)),
              ),
            ),

            if (_selected != null) ...[
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // ── Formulario ──────────────────────────────────────────────
              Text('Datos de la película',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),

              // Poster
              if (_selected!.posterPath != null)
                Center(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CachedNetworkImage(
                          imageUrl:
                              '${AppConstants.tmdbImageW500}${_selected!.posterPath}',
                          height: 200,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            width: 133,
                            height: 200,
                            color: AppColors.surfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Field(
                        ctrl: _titleCtrl,
                        label: 'Título',
                        validator: (v) =>
                            v!.isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 14),
                    _Field(
                        ctrl: _descCtrl,
                        label: 'Descripción',
                        maxLines: 4),
                    const SizedBox(height: 14),
                    _Field(ctrl: _genreCtrl, label: 'Género'),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: _Field(
                              ctrl: _yearCtrl,
                              label: 'Año',
                              keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _Field(
                              ctrl: _duraCtrl,
                              label: 'Duración (min)',
                              keyboardType: TextInputType.number)),
                    ]),
                    const SizedBox(height: 14),
                    _Field(
                        ctrl: _ratingCtrl,
                        label: 'Calificación TMDB',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        prefixIcon: const Icon(Icons.star,
                            color: AppColors.gold, size: 18)),
                    const SizedBox(height: 16),
                    // Estado toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Estado',
                              style: TextStyle(
                                  color: AppColors.textSecondary)),
                          Row(children: [
                            Text(
                              _estadoActiva ? 'Activa' : 'Inactiva',
                              style: TextStyle(
                                color: _estadoActiva
                                    ? AppColors.success
                                    : AppColors.textTertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: _estadoActiva,
                              onChanged: (v) =>
                                  setState(() => _estadoActiva = v),
                            ),
                          ]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5),
                              )
                            : const Text('Guardar película'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _SearchResultCard extends StatelessWidget {
  final MovieModel movie;
  final bool isSelected;
  final VoidCallback onTap;

  const _SearchResultCard({
    required this.movie,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              movie.posterPath != null
                  ? CachedNetworkImage(
                      imageUrl:
                          '${AppConstants.tmdbImageW92}${movie.posterPath}',
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          color: AppColors.surfaceVariant),
                      errorWidget: (_, __, ___) =>
                          Container(color: AppColors.surfaceVariant,
                              child: const Icon(Icons.movie,
                                  color: AppColors.textTertiary)),
                    )
                  : Container(
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.movie,
                          color: AppColors.textTertiary, size: 40),
                    ),
              // Overlay con título
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movie.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                      if (movie.year > 0)
                        Text(movie.year.toString(),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 9)),
                    ],
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 4, right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle),
                    child: const Icon(Icons.check,
                        color: Colors.white, size: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;

  const _Field({
    required this.ctrl,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon,
      ),
    );
  }
}
