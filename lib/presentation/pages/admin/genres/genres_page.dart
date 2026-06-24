import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/genre.dart';
import '../../../providers/movie_provider.dart';

class GenresPage extends ConsumerWidget {
  const GenresPage({super.key});

  static const _icons = [
    Icons.flash_on, Icons.explore, Icons.rocket_launch,
    Icons.sentiment_very_satisfied, Icons.gavel, Icons.theater_comedy,
    Icons.auto_fix_high, Icons.warning_amber, Icons.search,
    Icons.favorite, Icons.bolt, Icons.psychology,
  ];

  IconData _iconForIndex(int index) => _icons[index % _icons.length];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genresAsync = ref.watch(genresProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Géneros',
                style: Theme.of(context).textTheme.headlineMedium),
            Text('Administra los géneros',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () =>
                  _showDialog(context, ref),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nuevo género'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                textStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: genresAsync.when(
        data: (genres) {
          if (genres.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_offer_outlined,
                      color: AppColors.textTertiary, size: 64),
                  SizedBox(height: 12),
                  Text('No hay géneros registrados.',
                      style:
                          TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: genres.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 16),
            itemBuilder: (context, i) => _GenreTile(
              genre: genres[i],
              icon: _iconForIndex(i),
              onEdit: () => _showDialog(context, ref, genre: genres[i]),
              onDelete: () => _confirmDelete(context, ref, genres[i]),
            ),
          );
        },
        loading: () => const Center(
            child:
                CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: AppColors.primary))),
      ),
    );
  }

  void _showDialog(BuildContext context, WidgetRef ref,
      {Genre? genre}) {
    final ctrl =
        TextEditingController(text: genre?.nombre ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Text(
          genre == null ? 'Nuevo género' : 'Editar género',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration:
              const InputDecoration(labelText: 'Nombre del género'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final nombre = ctrl.text.trim();
              if (nombre.isEmpty) return;
              if (genre == null) {
                await ref.read(localDsProvider).insertGenre(nombre);
              } else {
                await ref
                    .read(localDsProvider)
                    .updateGenre(genre.id!, nombre);
              }
              ref.invalidate(genresProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child:
                Text(genre == null ? 'Agregar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, Genre genre) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('Eliminar género',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          '¿Eliminar el género "${genre.nombre}"?',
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
              await ref
                  .read(localDsProvider)
                  .deleteGenre(genre.id!);
              ref.invalidate(genresProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _GenreTile extends StatelessWidget {
  final Genre genre;
  final IconData icon;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _GenreTile({
    required this.genre,
    required this.icon,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary10,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(genre.nombre,
          style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text('${genre.cantidadPeliculas} películas',
          style: Theme.of(context).textTheme.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: onEdit,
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
}
