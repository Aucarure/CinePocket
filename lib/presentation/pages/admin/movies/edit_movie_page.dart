import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';

class EditMoviePage extends ConsumerStatefulWidget {
  final MovieModel movie;
  const EditMoviePage({super.key, required this.movie});

  @override
  ConsumerState<EditMoviePage> createState() => _EditMoviePageState();
}

class _EditMoviePageState extends ConsumerState<EditMoviePage> {
  final _formKey = GlobalKey<FormState>();

  late final _titleCtrl  = TextEditingController(text: widget.movie.titulo);
  late final _descCtrl   = TextEditingController(text: widget.movie.descripcion);
  late final _genreCtrl  = TextEditingController(text: widget.movie.genero);
  late final _yearCtrl   = TextEditingController(text: widget.movie.year > 0 ? widget.movie.year.toString() : '');
  late final _duraCtrl   = TextEditingController(text: widget.movie.duracion?.toString() ?? '');
  late bool _estadoActiva = widget.movie.isActive;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _genreCtrl.dispose();
    _yearCtrl.dispose();
    _duraCtrl.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final updated = widget.movie.copyWith(
        titulo:       _titleCtrl.text.trim(),
        descripcion:  _descCtrl.text.trim(),
        genero:       _genreCtrl.text.trim(),
        fechaEstreno: '${_yearCtrl.text.trim()}-01-01',
        duracion:     int.tryParse(_duraCtrl.text.trim()),
        estado:       _estadoActiva ? 'Activa' : 'Inactiva',
      );

      await ref.read(localDsProvider).updateMovie(updated);

      ref.invalidate(localMoviesProvider);
      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(recentMoviesProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('"${updated.titulo}" actualizada correctamente'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ));
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error al actualizar: $e'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Editar Película',
            style: Theme.of(context).textTheme.headlineMedium),
        leading: const BackButton(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _saving ? null : _update,
              child: const Text('Actualizar',
                  style: TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Poster actual
              if (widget.movie.posterPath != null)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl:
                          '${AppConstants.tmdbImageW500}${widget.movie.posterPath}',
                      height: 200,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          width: 133, height: 200,
                          color: AppColors.surfaceVariant),
                      errorWidget: (_, __, ___) => Container(
                          width: 133, height: 200,
                          color: AppColors.surfaceVariant,
                          child: const Icon(Icons.movie,
                              color: AppColors.textTertiary, size: 40)),
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Calificación TMDB (solo lectura, viene de la API)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(children: [
                  const Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
                  const SizedBox(width: 8),
                  Text('Calificación TMDB',
                      style: const TextStyle(color: AppColors.textSecondary)),
                  const Spacer(),
                  Text(
                    widget.movie.calificacionTmdb > 0
                        ? widget.movie.calificacionTmdb.toStringAsFixed(1)
                        : '—',
                    style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  const SizedBox(width: 4),
                  const Text('/10',
                      style: TextStyle(
                          color: AppColors.textTertiary, fontSize: 12)),
                ]),
              ),
              const SizedBox(height: 16),

              _Field(ctrl: _titleCtrl, label: 'Título',
                  validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 14),
              _Field(ctrl: _descCtrl, label: 'Descripción', maxLines: 4),
              const SizedBox(height: 14),
              _Field(ctrl: _genreCtrl, label: 'Género'),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: _Field(
                        ctrl: _yearCtrl, label: 'Año',
                        keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(
                    child: _Field(
                        ctrl: _duraCtrl, label: 'Duración (min)',
                        keyboardType: TextInputType.number)),
              ]),
              const SizedBox(height: 16),

              // Estado
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Estado',
                        style: TextStyle(color: AppColors.textSecondary)),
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
              const SizedBox(height: 28),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _update,
                  child: _saving
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Text('Actualizar película'),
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

  const _Field({
    required this.ctrl,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label),
    );
  }
}
