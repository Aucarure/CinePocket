import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/user.dart';
import '../../../providers/movie_provider.dart';

class EditUserPage extends ConsumerStatefulWidget {
  /// null = crear nuevo usuario
  final AppUser? user;
  const EditUserPage({super.key, this.user});

  bool get isNew => user == null;

  @override
  ConsumerState<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends ConsumerState<EditUserPage> {
  final _formKey   = GlobalKey<FormState>();
  late final _nameCtrl  = TextEditingController(text: widget.user?.nombre ?? '');
  late final _emailCtrl = TextEditingController(text: widget.user?.correo ?? '');
  late final _passCtrl  = TextEditingController();
  late String _rol    = widget.user?.rol    ?? 'user';
  late bool   _activo = widget.user?.estado == 'Activo' || widget.user == null;
  bool _showPass = false;
  bool _saving   = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final ds = ref.read(localDsProvider);
      final user = AppUser(
        id:         widget.user?.id,
        nombre:     _nameCtrl.text.trim(),
        correo:     _emailCtrl.text.trim(),
        rol:        _rol,
        estado:     _activo ? 'Activo' : 'Inactivo',
        contrasena: widget.isNew ? _passCtrl.text : null,
      );

      if (widget.isNew) {
        await ds.insertUser(user);
      } else {
        // Si la contraseña está vacía no la actualiza
        await ds.updateUser(
          user,
          nuevaContrasena: _passCtrl.text.isEmpty ? null : _passCtrl.text,
        );
      }

      ref.invalidate(usersProvider);
      ref.invalidate(dashboardStatsProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.isNew
            ? '"${user.nombre}" creado correctamente'
            : '"${user.nombre}" actualizado correctamente'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ));
      Navigator.of(context).pop();
    } on Exception catch (e) {
      String msg = e.toString();
      if (msg.contains('UNIQUE')) msg = 'El correo ya está registrado.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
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
        title: Text(
          widget.isNew ? 'Nuevo Usuario' : 'Editar Usuario',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        leading: const BackButton(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _saving ? null : _save,
              child: Text(
                widget.isNew ? 'Crear' : 'Actualizar',
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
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
              // Avatar
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: _rol == 'admin'
                      ? AppColors.primary20
                      : AppColors.surfaceVariant,
                  child: Text(
                    _nameCtrl.text.isNotEmpty
                        ? _nameCtrl.text
                            .split(' ')
                            .take(2)
                            .map((w) => w[0])
                            .join()
                            .toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: _rol == 'admin'
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Nombre
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 14),

              // Correo
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Requerido';
                  if (!v.contains('@')) return 'Correo inválido';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Contraseña
              TextFormField(
                controller: _passCtrl,
                obscureText: !_showPass,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: widget.isNew
                      ? 'Contraseña'
                      : 'Nueva contraseña (vacío = no cambiar)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPass
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textTertiary,
                    ),
                    onPressed: () => setState(() => _showPass = !_showPass),
                  ),
                ),
                validator: (v) {
                  if (widget.isNew && (v == null || v.isEmpty)) {
                    return 'La contraseña es requerida';
                  }
                  if (v != null && v.isNotEmpty && v.length < 4) {
                    return 'Mínimo 4 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Rol
              Text('Rol',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                    child: _RolOption(
                  label: 'Usuario',
                  icon: Icons.person,
                  selected: _rol == 'user',
                  onTap: () => setState(() => _rol = 'user'),
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: _RolOption(
                  label: 'Administrador',
                  icon: Icons.admin_panel_settings,
                  selected: _rol == 'admin',
                  onTap: () => setState(() => _rol = 'admin'),
                )),
              ]),
              const SizedBox(height: 20),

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
                    const Text('Estado de la cuenta',
                        style:
                            TextStyle(color: AppColors.textSecondary)),
                    Row(children: [
                      Text(
                        _activo ? 'Activo' : 'Inactivo',
                        style: TextStyle(
                          color: _activo
                              ? AppColors.success
                              : AppColors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch(
                          value: _activo,
                          onChanged: (v) => setState(() => _activo = v)),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : Text(widget.isNew
                          ? 'Crear usuario'
                          : 'Actualizar usuario'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RolOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RolOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary20 : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: selected
                    ? AppColors.primary
                    : AppColors.textTertiary,
                size: 24),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                  color: selected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                )),
          ],
        ),
      ),
    );
  }
}
