import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/user.dart';
import '../../../providers/movie_provider.dart';
import 'edit_user_page.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppUser> _filter(List<AppUser> users) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return users;
    return users.where((u) {
      return u.nombre.toLowerCase().contains(q) ||
          u.correo.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Usuarios',
                style: Theme.of(context).textTheme.headlineMedium),
            Text('Gestiona los usuarios registrados',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditUserPage()),
              ),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Nuevo'),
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
      body: Column(
        children: [
          // Buscador funcional
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o correo...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: usersAsync.when(
              data: (all) {
                final users = _filter(all);
                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _query.isNotEmpty
                              ? Icons.search_off
                              : Icons.people_outline,
                          color: AppColors.textTertiary,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _query.isNotEmpty
                              ? 'Sin resultados para "$_query"'
                              : 'No hay usuarios registrados.',
                          style: const TextStyle(
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: users.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (context, i) => _UserTile(
                    user: users[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => EditUserPage(user: users[i])),
                    ),
                    onDelete: () => _confirmDelete(context, users[i]),
                    onToggle: () async {
                      final nuevo =
                          users[i].isActive ? 'Inactivo' : 'Activo';
                      await ref
                          .read(localDsProvider)
                          .updateUserEstado(users[i].id!, nuevo);
                      ref.invalidate(usersProvider);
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

  void _confirmDelete(BuildContext context, AppUser user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('¿Eliminar usuario?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Se eliminará a "${user.nombre}" y todas sus calificaciones.',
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
              await ref.read(localDsProvider).deleteUser(user.id!);
              ref.invalidate(usersProvider);
              ref.invalidate(dashboardStatsProvider);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ── Tile de usuario ───────────────────────────────────────────────────────────

class _UserTile extends StatelessWidget {
  final AppUser user;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _UserTile({
    required this.user,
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
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: user.isAdmin
            ? AppColors.primary20
            : AppColors.surfaceVariant,
        child: Text(
          user.initials,
          style: TextStyle(
            color: user.isAdmin
                ? AppColors.primary
                : AppColors.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
      title: Row(children: [
        Flexible(
          child: Text(user.nombre,
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 6),
        _RolBadge(rol: user.rol),
      ]),
      subtitle: Text(user.correo,
          style: Theme.of(context).textTheme.bodySmall,
          overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: user.isAdmin ? null : onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: user.isActive
                    ? AppColors.success15
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                user.isActive ? 'Activo' : 'Inactivo',
                style: TextStyle(
                  color: user.isActive
                      ? AppColors.success
                      : AppColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          PopupMenuButton<_UserAction>(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textTertiary, size: 20),
            color: AppColors.surfaceCard,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            onSelected: (action) {
              switch (action) {
                case _UserAction.edit:
                  onTap();
                case _UserAction.toggle:
                  if (!user.isAdmin) onToggle();
                case _UserAction.delete:
                  if (!user.isAdmin) onDelete();
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: _UserAction.edit,
                child: Row(children: [
                  Icon(Icons.edit_outlined,
                      size: 18, color: AppColors.textSecondary),
                  SizedBox(width: 10),
                  Text('Editar datos',
                      style: TextStyle(color: AppColors.textPrimary)),
                ]),
              ),
              if (!user.isAdmin)
                PopupMenuItem(
                  value: _UserAction.toggle,
                  child: Row(children: [
                    Icon(
                      user.isActive
                          ? Icons.block_outlined
                          : Icons.check_circle_outline,
                      size: 18,
                      color: user.isActive
                          ? AppColors.warning
                          : AppColors.success,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      user.isActive ? 'Desactivar' : 'Activar',
                      style: TextStyle(
                          color: user.isActive
                              ? AppColors.warning
                              : AppColors.success),
                    ),
                  ]),
                ),
              if (!user.isAdmin)
                const PopupMenuItem(
                  value: _UserAction.delete,
                  child: Row(children: [
                    Icon(Icons.delete_outline,
                        size: 18, color: AppColors.primary),
                    SizedBox(width: 10),
                    Text('Eliminar',
                        style: TextStyle(color: AppColors.primary)),
                  ]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _UserAction { edit, toggle, delete }

class _RolBadge extends StatelessWidget {
  final String rol;
  const _RolBadge({required this.rol});

  @override
  Widget build(BuildContext context) {
    final isAdmin = rol == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isAdmin ? AppColors.primary20 : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isAdmin ? 'Admin' : 'Usuario',
        style: TextStyle(
          color: isAdmin ? AppColors.primary : AppColors.textTertiary,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
